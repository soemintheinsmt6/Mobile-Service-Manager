import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/theme/app_theme.dart';
import 'package:mobile_service_manager/data/database/object_box.dart';
import 'package:mobile_service_manager/data/models/brand.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/providers/brand_provider.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';
import 'package:mobile_service_manager/presentation/providers/trash_service_item_provider.dart';
import 'package:mobile_service_manager/presentation/screens/setting_screen.dart';
import 'package:mobile_service_manager/presentation/widgets/loading_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_file_picker.dart';
import '../helpers/test_object_box.dart';

/// Creates and restores backups from the settings screen, with a real
/// database and real files. Only the file dialogs are faked.
void main() {
  late ObjectBox box;
  late File file;

  ServiceItem addService(String customer, {bool isTrash = false}) {
    final item = ServiceItem(
      invoiceId: 1,
      customerName: customer,
      phoneNumber: '09123',
      model: 'S24',
      imei: '',
      issueDate: DateTime.now().toString(),
      isTrash: isTrash,
    );
    box.insertServiceItem(item);
    return item;
  }

  setUp(() async {
    if (objectBoxSkipReason != null) return;
    SharedPreferences.setMockInitialValues({});
    box = await openTestObjectBox();

    final folder = Directory.systemTemp.createTempSync('backup_scenario');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File('${folder.path}/backup.json');
    FilePicker.platform = FakeFilePicker(file.path);
  });

  Future<ProviderContainer> pumpSettings(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [objectBoxProvider.overrideWithValue(box)],
      child: MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: buildAppTheme(),
        home: const SettingScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
        tester.element(find.byType(SettingScreen)));
  }

  /// Files and isolates work in real time, the screen in test time.
  Future<void> waitUntilDone(WidgetTester tester) async {
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 60));
      if (find.byType(LoadingOverlay).evaluate().isEmpty) return;
    }
    fail('Still loading');
  }

  Future<void> createBackup(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Create Backup'));
    await tester.pump();
    expect(find.byType(LoadingOverlay), findsOneWidget);
    await waitUntilDone(tester);
  }

  Future<void> restore(WidgetTester tester, String button,
      {String answer = 'Restore'}) async {
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    await tester.tap(find.text(answer));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await waitUntilDone(tester);
  }

  /// What the lists in the app show.
  void expectShown(ProviderContainer app,
      {required List<String> services,
      required List<String> bin,
      required List<String> brands}) {
    expect(
        app.read(serviceItemsProvider).map((e) => e.customerName), services);
    expect(app.read(trashServiceItemProvider).map((e) => e.customerName), bin);
    expect(app.read(brandsProvider).map((e) => e.name), brands);
  }

  void testBackup(String description, WidgetTesterCallback callback) =>
      testWidgets(description, callback, skip: objectBoxSkipReason != null);

  testBackup('replace goes back to the backup and updates the lists',
      (tester) async {
    box.insertBrand(Brand(name: 'Samsung'));
    final kept = addService('Kept');
    addService('In the bin', isTrash: true);
    final app = await pumpSettings(tester);

    await createBackup(tester);
    expect(find.textContaining('Backup created successfully'), findsOneWidget);
    expect(file.existsSync(), isTrue);

    // Everything changes after the backup.
    box.deleteServiceItem(kept.id);
    addService('Added later');
    box.insertBrand(Brand(name: 'Added later'));
    app.read(serviceItemsProvider.notifier).loadServiceItems();
    app.read(trashServiceItemProvider.notifier).loadTrashItems();
    app.read(brandsProvider.notifier).loadBrands();
    expectShown(app,
        services: ['Added later'],
        bin: ['In the bin'],
        brands: ['Samsung', 'Added later']);

    await restore(tester, 'Replace All Data');
    expectShown(app,
        services: ['Kept'], bin: ['In the bin'], brands: ['Samsung']);
  });

  testBackup('merge brings back what is missing and keeps what is new',
      (tester) async {
    box.insertBrand(Brand(name: 'Samsung'));
    final lost = addService('Lost');
    final app = await pumpSettings(tester);
    await createBackup(tester);

    box.deleteServiceItem(lost.id);
    addService('Added later');

    await restore(tester, 'Merge Data');
    expectShown(app,
        services: ['Added later', 'Lost'], bin: [], brands: ['Samsung']);
  });

  testBackup('cancelling the question changes nothing', (tester) async {
    addService('Kept');
    final app = await pumpSettings(tester);
    await createBackup(tester);
    addService('Added later');

    await restore(tester, 'Replace All Data', answer: 'Cancel');
    app.read(serviceItemsProvider.notifier).loadServiceItems();
    expectShown(app, services: ['Kept', 'Added later'], bin: [], brands: []);
  });

  for (final (name, contents) in [
    ('a file that is not JSON', 'not a backup'),
    ('an empty file', ''),
    ('another JSON file', '{"name": "something else"}'),
  ]) {
    testBackup('$name shows an error and changes nothing', (tester) async {
      addService('Kept');
      final app = await pumpSettings(tester);
      file.writeAsStringSync(contents);

      await restore(tester, 'Replace All Data');

      expect(find.textContaining('Error restoring backup:'), findsOneWidget);
      expect(find.byType(LoadingOverlay), findsNothing);
      app.read(serviceItemsProvider.notifier).loadServiceItems();
      expectShown(app, services: ['Kept'], bin: [], brands: []);
    });
  }

  testBackup('a folder that cannot be written shows an error', (tester) async {
    await pumpSettings(tester);
    FilePicker.platform = FakeFilePicker('${file.path}/missing/backup.json');

    await createBackup(tester);
    expect(find.textContaining('Error creating backup:'), findsOneWidget);
  });
}
