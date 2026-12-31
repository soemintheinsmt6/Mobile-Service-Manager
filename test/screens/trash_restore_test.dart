import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/theme/app_theme.dart';
import 'package:mobile_service_manager/data/database/object_box.dart';
import 'package:mobile_service_manager/data/models/brand.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';
import 'package:mobile_service_manager/presentation/providers/trash_service_item_provider.dart';
import 'package:mobile_service_manager/presentation/screens/trash_list_screen.dart';

import '../helpers/test_object_box.dart';

/// Restores services from the trash screen, with a real database.
void main() {
  late ObjectBox box;

  setUp(() async {
    if (objectBoxSkipReason != null) return;
    box = await openTestObjectBox();
  });

  void addService(int invoiceId, {Brand? brand, bool isTrash = true}) {
    box.insertServiceItem(ServiceItem(
      invoiceId: invoiceId,
      customerName: 'Customer $invoiceId',
      phoneNumber: '09123',
      model: 'S24',
      imei: '',
      issueDate: DateTime.now().toString(),
      isTrash: isTrash,
    )..brand.target = brand);
  }

  Future<ProviderContainer> pumpTrash(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      overrides: [objectBoxProvider.overrideWithValue(box)],
      child: MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: buildAppTheme(),
        home: const TrashListScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final app =
        ProviderScope.containerOf(tester.element(find.byType(TrashListScreen)));
    // The service list is already open in the app.
    app.read(serviceItemsProvider);
    return app;
  }

  final restoreButton = find.widgetWithText(FilledButton, 'Restore');

  bool canRestore(WidgetTester tester) =>
      tester.widget<FilledButton>(restoreButton).onPressed != null;

  Future<void> restore(WidgetTester tester, int invoiceId) async {
    await tester.tap(find.text('$invoiceId'));
    await tester.pumpAndSettle();
    await tester.tap(restoreButton);
    await tester.pumpAndSettle();
  }

  List<int> invoices(List<ServiceItem> items) =>
      [for (final item in items) item.invoiceId];

  void testTrash(String description, WidgetTesterCallback callback) =>
      testWidgets(description, callback, skip: objectBoxSkipReason != null);

  testTrash('a restored service moves from the trash to the service list',
      (tester) async {
    final brand = Brand(name: 'Samsung');
    box.insertBrand(brand);
    addService(1041, brand: brand);
    addService(1042);
    final app = await pumpTrash(tester);
    expect(app.read(serviceItemsProvider), isEmpty);

    await restore(tester, 1041);

    expect(find.text('1041'), findsNothing);
    expect(find.text('1042'), findsOneWidget);
    expect(find.text('Invoice 1041 was restored'), findsOneWidget);
    final restored = app.read(serviceItemsProvider).single;
    expect(restored.invoiceId, 1041);
    expect(restored.isTrash, isFalse);
    expect(restored.brand.target?.name, 'Samsung');
  });

  testTrash('Restore needs a selected service', (tester) async {
    addService(1041);
    addService(1042);
    await pumpTrash(tester);
    expect(canRestore(tester), isFalse);

    await tester.tap(find.text('1041'));
    await tester.pumpAndSettle();
    expect(canRestore(tester), isTrue);

    await tester.tap(restoreButton);
    await tester.pumpAndSettle();
    expect(canRestore(tester), isFalse);
  });

  testTrash('restoring the last service leaves an empty trash', (tester) async {
    addService(1041);
    await pumpTrash(tester);

    await restore(tester, 1041);

    expect(find.text('The trash is empty'), findsOneWidget);
    expect(canRestore(tester), isFalse);
  });

  testTrash('the page fills up again after restoring', (tester) async {
    for (var i = 1; i <= 51; i++) {
      addService(1000 + i);
    }
    final app = await pumpTrash(tester);
    expect(find.text('1–50 of 51'), findsOneWidget);

    await restore(tester, app.read(trashServiceItemProvider).first.invoiceId);

    // 51 - 1 = 50, all on the first page of 50.
    expect(app.read(trashServiceItemProvider), hasLength(50));
    expect(find.text('1–50 of 50'), findsOneWidget);
  });

  testTrash('restoring the only service of the last page goes one page back',
      (tester) async {
    for (var i = 1; i <= 51; i++) {
      addService(1000 + i);
    }
    final app = await pumpTrash(tester);
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('51–51 of 51'), findsOneWidget);

    await restore(tester, app.read(trashServiceItemProvider).single.invoiceId);

    expect(app.read(trashServiceItemProvider), hasLength(50));
    expect(find.text('1–50 of 50'), findsOneWidget);
  });

  testTrash('several services can be restored at once', (tester) async {
    addService(1041);
    addService(1042);
    addService(1043);
    final app = await pumpTrash(tester);

    await tester.tap(find.text('1041'));
    await tester.tap(find.text('1042'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore (2)'));
    await tester.pumpAndSettle();

    expect(find.text('2 services were restored'), findsOneWidget);
    expect(invoices(app.read(trashServiceItemProvider)), [1043]);
    expect(invoices(app.read(serviceItemsProvider)),
        unorderedEquals([1041, 1042]));
    expect(canRestore(tester), isFalse);
  });

  testTrash('clicking a selected service again deselects it', (tester) async {
    addService(1041);
    await pumpTrash(tester);

    await tester.tap(find.text('1041'));
    await tester.pumpAndSettle();
    expect(canRestore(tester), isTrue);

    await tester.tap(find.text('1041'));
    await tester.pumpAndSettle();
    expect(canRestore(tester), isFalse);
  });

  testTrash('the header checkbox selects the whole page or nothing',
      (tester) async {
    for (var i = 1; i <= 51; i++) {
      addService(1000 + i);
    }
    final app = await pumpTrash(tester);

    await tester.tap(find.byTooltip('Select all'));
    await tester.pumpAndSettle();
    expect(find.text('Restore (50)'), findsOneWidget);

    await tester.tap(find.byTooltip('Select all'));
    await tester.pumpAndSettle();
    expect(canRestore(tester), isFalse);

    await tester.tap(find.byTooltip('Select all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore (50)'));
    await tester.pumpAndSettle();

    // 51 - 50 = 1
    expect(app.read(trashServiceItemProvider), hasLength(1));
    expect(find.text('1–1 of 1'), findsOneWidget);
    expect(app.read(serviceItemsProvider.notifier).totalCount, 50);
  });

  testTrash('changing the page clears the selection', (tester) async {
    for (var i = 1; i <= 51; i++) {
      addService(1000 + i);
    }
    await pumpTrash(tester);
    await tester.tap(find.byTooltip('Select all'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(canRestore(tester), isFalse);

    await tester.tap(find.byTooltip('Previous page'));
    await tester.pumpAndSettle();
    expect(canRestore(tester), isFalse);
  });

  testTrash('restoring keeps an active search', (tester) async {
    addService(1041);
    addService(2000, isTrash: false);
    addService(3000, isTrash: false);
    final app = await pumpTrash(tester);
    final services = app.read(serviceItemsProvider.notifier);
    services.quickSearch('2000');

    await restore(tester, 1041);

    expect(services.isSearchActive, isTrue);
    expect(invoices(app.read(serviceItemsProvider)), [2000]);

    services.resetSearch();
    expect(invoices(app.read(serviceItemsProvider)),
        unorderedEquals([1041, 2000, 3000]));
  });
}
