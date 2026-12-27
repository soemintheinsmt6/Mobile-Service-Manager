import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/theme/app_theme.dart';
import 'package:mobile_service_manager/data/models/brand.dart';
import 'package:mobile_service_manager/data/models/service_item.dart';
import 'package:mobile_service_manager/data/repositories/service_item_repository.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/main.dart';
import 'package:mobile_service_manager/presentation/providers/object_box_provider.dart';
import 'package:mobile_service_manager/presentation/providers/repository_providers.dart';
import 'package:mobile_service_manager/presentation/providers/service_item_provider.dart';
import 'package:mobile_service_manager/presentation/screens/brand_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/fault_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/revenue_screen.dart';
import 'package:mobile_service_manager/presentation/screens/service_item_form.dart';
import 'package:mobile_service_manager/presentation/screens/setting_screen.dart';
import 'package:mobile_service_manager/presentation/screens/technician_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/trash_list_screen.dart';
import 'package:mobile_service_manager/presentation/widgets/legacy_packages.dart';
import 'package:mobile_service_manager/presentation/widgets/text_fields/custom_multi_select_drop_down_text_field.dart';
import 'package:mobile_service_manager/presentation/widgets/titled_panel.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_config.dart';
import '../test_config.mocks.dart';

/// Renders every screen and dialog and fails on overflow or any other error.
///
/// Set SCREENSHOT_DIR to a folder to also save what was rendered there.
final _screenshotDir = Platform.environment['SCREENSHOT_DIR'];

/// The app's minimum window, and a common desktop size.
const _sizes = [Size(800, 600), Size(1440, 900)];

class _FakeServiceItems extends Fake implements ServiceItemRepository {
  _FakeServiceItems(this.items);

  final List<ServiceItem> items;

  @override
  PagedResult<ServiceItem> getTodayServiceItemsPaged(
          {required int limit, required int offset}) =>
      PagedResult(items: items, totalCount: items.length);

  @override
  PagedResult<ServiceItem> getTrashServiceItemsPaged(
          {required int limit, required int offset}) =>
      PagedResult(items: items, totalCount: items.length);

  @override
  int addServiceItem(ServiceItem item) => 0;

  @override
  List<ServiceItem> searchServiceItems({
    String? invoiceId,
    String? customerName,
    String? phoneNumber,
    Object? brand,
    Object? fault,
    Object? technician,
    String? deviceStatus,
    String? deliveryStatus,
    DateTime? specificDate,
    DateTime? fromDate,
    DateTime? toDate,
  }) =>
      items.where((e) => e.customerName.contains(customerName ?? '')).toList();
}

List<ServiceItem> _sampleItems() {
  final today = DateTime.now().toString();
  const statuses = ['in_progress', 'done', 'return', 'free'];
  final brands = TestDataFactory.createBrandList();
  final faults = TestDataFactory.createFaultList();

  return [
    for (var i = 0; i < 24; i++)
      TestDataFactory.createServiceItem(
        id: 0,
        invoiceId: 1041 + i,
        customerName: ['Aung Kyaw', 'Su Su Hlaing', 'မောင်မောင်'][i % 3],
        model: ['Galaxy S24 Ultra', '15 Pro Max', 'P60'][i % 3],
        issueDate: today,
        deliveryDate: i % 3 == 0 ? today : null,
        servicePrice: 45000 + i * 2500,
        expense: 20000,
        status: statuses[i % 4],
        location: i % 3 == 0 ? 'delivered' : 'in_store',
      )
        ..brand.target = brands[i % 3]
        ..faults.addAll(faults.take(i % 3 + 1)),
  ];
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final family in manifest) {
      final loader = FontLoader(family['family']);
      for (final font in family['fonts']) {
        loader.addFont(rootBundle.load(font['asset']));
      }
      await loader.load();
    }
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(1440, 900),
    Locale locale = const Locale('en'),
    bool isEmpty = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final items = isEmpty ? <ServiceItem>[] : _sampleItems();
    final MockObjectBox objectBox = TestUtils.createMockObjectBox();
    if (!isEmpty) {
      when(objectBox.getAllBrands())
          .thenReturn(TestDataFactory.createBrandList());
      when(objectBox.getAllTechnicians())
          .thenReturn(TestDataFactory.createTechnicianList());
      when(objectBox.getAllFaults())
          .thenReturn(TestDataFactory.createFaultList());
      when(objectBox.getAllServiceItems()).thenReturn(items);
    }

    await tester.pumpWidget(RepaintBoundary(
      child: ProviderScope(
        overrides: [
          objectBoxProvider.overrideWithValue(objectBox),
          serviceItemRepositoryProvider
              .overrideWithValue(_FakeServiceItems(items)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (_, child) => LegacyPackageBridge(child: child!),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildAppTheme(),
          home: screen,
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> check(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull);
    if (_screenshotDir == null) return;

    // Asset images only decode in real time.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first);
    // Tests draw shadows as solid outlines unless told otherwise.
    void repaint(RenderObject object) {
      object.markNeedsPaint();
      object.visitChildren(repaint);
    }

    debugDisableShadows = false;
    repaint(boundary);
    await tester.pumpAndSettle();
    debugDisableShadows = true;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_screenshotDir/$name.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  const screens = {
    'list': MainScreen(),
    'brands': BrandListScreen(),
    'technicians': TechnicianListScreen(),
    'errors': FaultListScreen(),
    'bin': TrashListScreen(),
    'revenue': RevenueScreen(),
    'settings': SettingScreen(),
  };

  for (final size in _sizes) {
    for (final locale in AppLocalizations.supportedLocales) {
      final suffix = '${size.width.toInt()}_${locale.languageCode}';

      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets('$name fits at $suffix', (tester) async {
          await pumpScreen(tester, screen, size: size, locale: locale);
          await check(tester, '${name}_$suffix');
        });

        testWidgets('$name fits at $suffix without data', (tester) async {
          await pumpScreen(tester, screen,
              size: size, locale: locale, isEmpty: true);
          await check(tester, '${name}_empty_$suffix');
        });
      }

      testWidgets('edit dialog fits at $suffix', (tester) async {
        await pumpScreen(tester, const MainScreen(),
            size: size, locale: locale);
        await tester.tap(find.text('1041'));
        await tester.pumpAndSettle();
        expect(find.textContaining('#1041'), findsOneWidget);
        await check(tester, 'edit_$suffix');
      });

      testWidgets('search dialog fits at $suffix', (tester) async {
        await pumpScreen(tester, const MainScreen(),
            size: size, locale: locale);
        await tester.tap(find.byIcon(Icons.search));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        await check(tester, 'search_$suffix');
      });

      testWidgets('about dialog fits at $suffix', (tester) async {
        await pumpScreen(tester, const SettingScreen(),
            size: size, locale: locale);
        await tester.tap(find.byIcon(Icons.info_outline));
        await tester.pumpAndSettle();
        await check(tester, 'about_$suffix');
      });
    }
  }

  testWidgets('the entry form is a side panel only when there is room',
      (tester) async {
    await pumpScreen(tester, const MainScreen());
    expect(find.byType(ServiceItemForm), findsOneWidget);

    await pumpScreen(tester, const MainScreen(), size: _sizes.first);
    expect(find.byType(ServiceItemForm), findsNothing);

    await tester.tap(find.text('New Service'));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceItemForm), findsOneWidget);
    await check(tester, 'new_800_en');
  });

  testWidgets('a service can be added with the entry form', (tester) async {
    await pumpScreen(tester, const MainScreen());
    final form = find.byType(ServiceItemForm);
    Finder field(int index) => find
        .descendant(of: form, matching: find.byType(TextFormField))
        .at(index);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Invoice ID is invalid'), findsOneWidget);
    await check(tester, 'form_error_1440_en');
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('Invoice ID is invalid'), findsNothing);

    await tester.enterText(field(0), '2001');
    await tester.enterText(field(1), 'Thida');
    await tester.tap(find
        .descendant(of: form, matching: find.byType(DropDownTextField))
        .first);
    await tester.pumpAndSettle();
    await check(tester, 'form_brands_1440_en');
    await tester.tap(find.text('Huawei').last);
    await tester.pumpAndSettle();
    await tester.enterText(field(3), 'Mate 70');
    await tester.tap(find
        .descendant(
            of: form,
            matching: find.byType(CustomMultiSelectDropDownTextField))
        .first);
    await tester.pumpAndSettle();
    // dropdown_textfield 1.2.0 throws a harmless TypeError when the user
    // clicks outside a closed dropdown that still has focus.
    expect(tester.takeException(), anyOf(isNull, isA<TypeError>()));
    await check(tester, 'form_errors_1440_en');
    await tester.tap(find.text('Battery Issue').last);
    await tester.pumpAndSettle();
    await check(tester, 'form_filled_1440_en');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(MainScreen)));
    final added = container.read(serviceItemsProvider).last;
    expect(added.invoiceId, 2001);
    expect(added.customerName, 'Thida');
    expect(added.brand.target?.name, 'Huawei');
    expect(added.model, 'Mate 70');
    expect(added.faults.map((e) => e.name), ['Battery Issue']);
    expect(find.text('1–25 of 25'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleting from the edit dialog asks first', (tester) async {
    await pumpScreen(tester, const MainScreen(), size: _sizes.first);
    await tester.tap(find.text('1041'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await check(tester, 'delete_800_en');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('#1041'), findsOneWidget);
  });

  testWidgets('searching shows the results, and Reset brings the list back',
      (tester) async {
    await pumpScreen(tester, const MainScreen(), size: _sizes.first);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Aung');
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();
    expect(find.text('8 results · Aung'), findsOneWidget);
    await check(tester, 'results_800_en');

    // Closing the dialog keeps the results and their description.
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('8 results · Aung'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Export'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the edit dialog shows statuses in Burmese', (tester) async {
    await pumpScreen(tester, const MainScreen(), locale: const Locale('my'));
    await tester.tap(find.text('1041'));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byType(Dialog), matching: find.text('လုပ်ဆောင်နေ')),
        findsOneWidget);
  });

  testWidgets('the revenue date type survives a change of date mode',
      (tester) async {
    await pumpScreen(tester, const RevenueScreen());
    await tester.tap(find.text('Issue Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delivery Date').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('From Date - To Date'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery Date'), findsOneWidget);
    await check(tester, 'revenue_range_1440_en');
  });

  testWidgets('a brand can be renamed with the Enter key', (tester) async {
    final renamed = <String>[];
    await pumpScreen(tester, const BrandListScreen());
    final container = ProviderScope.containerOf(
        tester.element(find.byType(BrandListScreen)));
    final objectBox = container.read(objectBoxProvider) as MockObjectBox;
    when(objectBox.insertBrand(any)).thenAnswer((call) {
      renamed.add((call.positionalArguments.single as Brand).name);
      return 1;
    });

    await tester.tap(find.byTooltip('Edit').first);
    await tester.pumpAndSettle();
    expect(find.byType(TitledPanel), findsOneWidget);
    await check(tester, 'rename_1440_en');
    await tester.enterText(find.byType(TextFormField), ' Xiaomi ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(renamed, ['Xiaomi']);
    expect(find.text('Xiaomi'), findsOneWidget);
  });
}
