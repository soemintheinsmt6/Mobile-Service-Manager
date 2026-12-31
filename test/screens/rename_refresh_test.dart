import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/theme/app_theme.dart';
import 'package:mobile_service_manager/data/database/object_box.dart';
import 'package:mobile_service_manager/data/models/brand.dart';
import 'package:mobile_service_manager/data/models/fault.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/data/models/technician.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/providers/brand_provider.dart';
import 'package:mobile_service_manager/presentation/providers/fault_provider.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';
import 'package:mobile_service_manager/presentation/providers/technician_provider.dart';
import 'package:mobile_service_manager/presentation/providers/trash_service_item_provider.dart';
import 'package:mobile_service_manager/presentation/screens/brand_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/service_item_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/trash_list_screen.dart';

import '../helpers/test_object_box.dart';

/// Renaming or deleting a brand, error or technician must show at once in
/// lists that were already loaded. Uses a real database.
void main() {
  late ObjectBox box;
  late ProviderContainer app;

  ServiceItem addService(int invoiceId,
      {bool isTrash = false, DateTime? issued}) {
    final item = ServiceItem(
      invoiceId: invoiceId,
      customerName: 'Thida',
      phoneNumber: '09123',
      model: 'S24',
      imei: '',
      issueDate: (issued ?? DateTime.now()).toString(),
      isTrash: isTrash,
    )
      ..brand.target = box.getAllBrands().first
      ..technician.target = box.getAllTechnicians().first
      ..faults.add(box.getAllFaults().first);
    box.insertServiceItem(item);
    return item;
  }

  setUp(() async {
    if (objectBoxSkipReason != null) return;
    box = await openTestObjectBox();
    box.insertBrand(Brand(name: 'Android'));
    box.insertTechnician(Technician(name: 'Aung'));
    box.insertFault(Fault(name: 'Screen'));
    addService(1);
    addService(2, isTrash: true);

    app = ProviderContainer(
        overrides: [objectBoxProvider.overrideWithValue(box)]);
    addTearDown(app.dispose);
  });

  /// Loads both lists with their names, as when the user has seen them.
  void openLists() {
    for (final provider in [serviceItemsProvider, trashServiceItemProvider]) {
      final item = app.read(provider).single;
      expect(item.brand.target?.name, 'Android');
      expect(item.technician.target?.name, 'Aung');
      expect(item.faults.single.name, 'Screen');
    }
  }

  test('new names show in the service list and the trash', () async {
    openLists();

    await app
        .read(brandsProvider.notifier)
        .updateBrand(app.read(brandsProvider).single..name = 'Android Phone');
    await app.read(techniciansProvider.notifier).updateTechnician(
        app.read(techniciansProvider).single..name = 'Aung Kyaw');
    await app
        .read(faultsProvider.notifier)
        .updateFault(app.read(faultsProvider).single..name = 'Broken Screen');

    for (final provider in [serviceItemsProvider, trashServiceItemProvider]) {
      final item = app.read(provider).single;
      expect(item.brand.target?.name, 'Android Phone');
      expect(item.technician.target?.name, 'Aung Kyaw');
      expect(item.faults.single.name, 'Broken Screen');
    }
  }, skip: objectBoxSkipReason);

  test('a deleted brand disappears from the lists', () async {
    openLists();

    await app
        .read(brandsProvider.notifier)
        .deleteBrand(app.read(brandsProvider).single.id);

    expect(app.read(serviceItemsProvider).single.brand.target, isNull);
    expect(app.read(trashServiceItemProvider).single.brand.target, isNull);
  }, skip: objectBoxSkipReason);

  test('renaming keeps an active search', () async {
    // An older service, which only a search shows.
    addService(3, issued: DateTime(2024));
    final services = app.read(serviceItemsProvider.notifier);
    services.quickSearch('3');
    expect(app.read(serviceItemsProvider).map((e) => e.invoiceId), contains(3));
    final before = [
      for (final item in app.read(serviceItemsProvider)) item.invoiceId
    ];
    expect(app.read(serviceItemsProvider).first.brand.target?.name, 'Android');

    await app
        .read(brandsProvider.notifier)
        .updateBrand(app.read(brandsProvider).single..name = 'Android Phone');

    expect(services.isSearchActive, isTrue);
    expect([for (final item in app.read(serviceItemsProvider)) item.invoiceId],
        before);
    expect(app.read(serviceItemsProvider).first.brand.target?.name,
        'Android Phone');
  }, skip: objectBoxSkipReason);

  testWidgets('a brand renamed on its page shows on the other pages',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> open(Widget screen) async {
      await tester.pumpWidget(UncontrolledProviderScope(
        container: app,
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildAppTheme(),
          home: screen,
        ),
      ));
      await tester.pumpAndSettle();
    }

    await open(const ServiceItemListScreen());
    expect(find.text('Android S24'), findsOneWidget);
    await open(const TrashListScreen());
    expect(find.text('Android S24'), findsOneWidget);

    await open(const BrandListScreen());
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Android Phone');
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    await open(const ServiceItemListScreen());
    expect(find.text('Android Phone S24'), findsOneWidget);
    await open(const TrashListScreen());
    expect(find.text('Android Phone S24'), findsOneWidget);
  }, skip: objectBoxSkipReason != null);
}
