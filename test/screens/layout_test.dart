import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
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
import 'package:mobile_service_manager/presentation/screens/edit_service_item_screen.dart';
import 'package:mobile_service_manager/presentation/screens/fault_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/revenue_screen.dart';
import 'package:mobile_service_manager/presentation/screens/service_item_form.dart';
import 'package:mobile_service_manager/presentation/screens/setting_screen.dart';
import 'package:mobile_service_manager/presentation/screens/technician_list_screen.dart';
import 'package:mobile_service_manager/presentation/screens/trash_list_screen.dart';
import 'package:mobile_service_manager/presentation/widgets/form_section.dart';
import 'package:mobile_service_manager/presentation/widgets/legacy_packages.dart';
import 'package:mobile_service_manager/presentation/widgets/service_table.dart';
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
  final updated = <ServiceItem>[];

  @override
  PagedResult<ServiceItem> getTodayServiceItemsPaged(
          {required int limit, required int offset}) =>
      PagedResult(items: items, totalCount: items.length);

  @override
  PagedResult<ServiceItem> getTrashServiceItemsPaged(
          {required int limit, required int offset}) =>
      PagedResult(items: items, totalCount: items.length);

  @override
  int addServiceItem(ServiceItem item) => 900;

  @override
  int updateServiceItem(ServiceItem item) {
    updated.add(item);
    return item.id;
  }

  @override
  bool deleteServiceItem(int id) => true;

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
      items
          .where((e) =>
              ['', null, '${e.invoiceId}'].contains(invoiceId) &&
              e.customerName.contains(customerName ?? '') &&
              e.phoneNumber.contains(phoneNumber ?? ''))
          .toList();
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
        ..faults.addAll(faults.take(i % 3 + 1))
        // Last, because relations of a stored item need a real database.
        ..id = 100 + i,
  ];
}

/// Runs as on macOS, with its font and room for the window buttons.
void _testApp(String description, WidgetTesterCallback callback) =>
    testWidgets(description, callback,
        variant: TargetPlatformVariant.only(TargetPlatform.macOS));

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

    // Tests cannot use system fonts by name. Elsewhere, any real font will do.
    final systemFont = File('/System/Library/Fonts/SFNS.ttf');
    await (FontLoader('.AppleSystemUIFont')
          ..addFont(systemFont.existsSync()
              ? systemFont.readAsBytes().then(ByteData.sublistView)
              : rootBundle.load('assets/fonts/Montserrat-Regular.ttf')))
        .load();
  });

  late _FakeServiceItems repository;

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
    repository = _FakeServiceItems(items);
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
          serviceItemRepositoryProvider.overrideWithValue(repository),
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

  Finder textField(String label) => find.descendant(
      of: find.widgetWithText(FormTextRow, label),
      matching: find.byType(TextField));

  Finder inRow(String label, Finder matching) => find.descendant(
      of: find.widgetWithText(FormRow, label), matching: matching);

  Finder inDetails(Finder matching) => find.descendant(
      of: find.byType(EditServiceItemScreen), matching: matching);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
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
        _testApp('$name fits at $suffix', (tester) async {
          await pumpScreen(tester, screen, size: size, locale: locale);
          await check(tester, '${name}_$suffix');
        });

        _testApp('$name fits at $suffix without data', (tester) async {
          await pumpScreen(tester, screen,
              size: size, locale: locale, isEmpty: true);
          await check(tester, '${name}_empty_$suffix');
        });
      }

      _testApp('the details panel fits at $suffix', (tester) async {
        await pumpScreen(tester, const MainScreen(),
            size: size, locale: locale);
        await tap(tester, find.text('1041'));
        expect(find.byType(EditServiceItemScreen), findsOneWidget);
        await check(tester, 'details_$suffix');
      });

      _testApp('the new service dialog fits at $suffix', (tester) async {
        await pumpScreen(tester, const MainScreen(),
            size: size, locale: locale);
        await tap(tester, find.byIcon(CupertinoIcons.add));
        expect(find.byType(ServiceItemForm), findsOneWidget);
        await check(tester, 'new_$suffix');
      });

      _testApp('the filters dialog fits at $suffix', (tester) async {
        await pumpScreen(tester, const MainScreen(),
            size: size, locale: locale);
        await tap(tester, find.byIcon(CupertinoIcons.slider_horizontal_3));
        expect(find.byType(Dialog), findsOneWidget);
        await check(tester, 'search_$suffix');
      });

      _testApp('the search results fit at $suffix', (tester) async {
        await pumpScreen(tester, const MainScreen(),
            size: size, locale: locale);
        await tester.enterText(find.byType(TextField), 'Aung');
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
        expect(find.byIcon(CupertinoIcons.square_arrow_down), findsOneWidget);
        await check(tester, 'results_$suffix');
      });

      _testApp('the trash fits at $suffix with a selected service',
          (tester) async {
        await pumpScreen(tester, const TrashListScreen(),
            size: size, locale: locale);
        await tap(tester, find.text('1042'));
        await tap(tester, find.text('1044'));
        await check(tester, 'bin_selected_$suffix');
      });

      _testApp('the about dialog fits at $suffix', (tester) async {
        await pumpScreen(tester, const SettingScreen(),
            size: size, locale: locale);
        await tap(tester, find.byIcon(CupertinoIcons.info_circle));
        await check(tester, 'about_$suffix');
      });
    }
  }

  _testApp('the details sit beside the list only when there is room',
      (tester) async {
    await pumpScreen(tester, const MainScreen());
    await tap(tester, find.text('1041'));
    expect(tester.getRect(find.byType(ServiceTable)).right,
        tester.getRect(find.byType(EditServiceItemScreen)).left);

    // Shrinking the window keeps what was typed.
    await tester.enterText(textField('Customer Name'), 'Thida');
    tester.view.physicalSize = _sizes.first;
    await tester.pumpAndSettle();
    expect(find.text('Thida'), findsOneWidget);
    expect(tester.getRect(find.byType(ServiceTable)).right, 800);
    await check(tester, 'details_edited_800_en');
  });

  _testApp('the values of a form end on one line', (tester) async {
    await pumpScreen(tester, const MainScreen());
    await tap(tester, find.text('New Service'));

    // The space between the last text of a row and the end of the row.
    double gap(String label) {
      final row =
          find.ancestor(of: find.text(label), matching: find.byType(FormRow));
      final texts = find.descendant(of: row, matching: find.byType(Text));
      return tester.getRect(row).right - tester.getRect(texts.last).right;
    }

    for (final label in [
      'Invoice ID', 'Issue Date', 'Brand', 'Model', 'Accessories', //
      'Error', 'Technician', 'Remark', 'Price',
    ]) {
      expect(gap(label), moreOrLessEquals(30, epsilon: 0.5), reason: label);
    }

    // Typed text ends there too.
    await tester.enterText(textField('Model'), 'Mate 70');
    await tester.pumpAndSettle();
    final row = find.ancestor(
        of: textField('Model'), matching: find.byType(FormRow));
    final text = tester
        .state<EditableTextState>(
            find.descendant(of: row, matching: find.byType(EditableText)))
        .renderEditable;
    final end = text.localToGlobal(text
        .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 7))
        .last
        .toRect()
        .centerRight);
    expect(tester.getRect(row).right - end.dx,
        moreOrLessEquals(30, epsilon: 0.5));
  });

  _testApp('a service can be added', (tester) async {
    await pumpScreen(tester, const MainScreen());
    await tap(tester, find.text('New Service'));

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Invoice ID is invalid'), findsOneWidget);
    await check(tester, 'form_error_1440_en');
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('Invoice ID is invalid'), findsNothing);

    await tester.enterText(textField('Invoice ID'), '2001');
    await tester.enterText(textField('Customer Name'), 'Thida');
    await tap(tester, inRow('Brand', find.text('Required')));
    await check(tester, 'form_brands_1440_en');
    await tap(tester, find.text('Huawei'));
    await tester.enterText(textField('Model'), 'Mate 70');
    await tester.enterText(textField('Price'), '30000');
    await tap(tester, inRow('Error', find.text('Required')));
    await tap(tester, find.text('Battery Issue'));
    await tap(tester, find.text('Water Damage'));
    await check(tester, 'form_errors_1440_en');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tap(tester, find.text('SIM'));
    await check(tester, 'form_filled_1440_en');
    await tap(tester, find.text('Add'));

    final container =
        ProviderScope.containerOf(tester.element(find.byType(MainScreen)));
    final added = container.read(serviceItemsProvider).last;
    expect(added.invoiceId, 2001);
    expect(added.customerName, 'Thida');
    expect(added.brand.target?.name, 'Huawei');
    expect(added.model, 'Mate 70');
    expect(added.servicePrice, 30000);
    expect(added.simIncluded, isTrue);
    expect(added.status, 'in_progress');
    expect(added.location, 'in_store');
    expect(added.faults.map((e) => e.name), ['Battery Issue', 'Water Damage']);
    expect(find.text('1–25 of 25'), findsOneWidget);

    // The dialog closes and the new service opens in the details.
    expect(find.byType(ServiceItemForm), findsNothing);
    expect(inDetails(find.text('Huawei Mate 70')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _testApp('editing a service saves every changed field', (tester) async {
    await pumpScreen(tester, const MainScreen());
    await tap(tester, find.text('1042'));
    FilledButton save() =>
        tester.widget(find.widgetWithText(FilledButton, 'Save'));
    expect(save().onPressed, isNull);

    await tester.enterText(textField('Customer Name'), 'Thida');
    await tester.enterText(textField('Expense'), '10000');
    await tester.pumpAndSettle();
    expect(inDetails(find.text('37,500 Ks')), findsOneWidget);
    await tap(tester, inRow('Status', find.text('Done')));
    await check(tester, 'details_status_1440_en');
    await tap(tester, find.text('Free').last);
    await tap(tester, inRow('Delivery', find.text('In Store')));
    await tap(tester, find.text('Delivered').last);

    // A delivered service needs its date.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Delivery Date is needed to fill'), findsOneWidget);
    expect(repository.updated, isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    await tap(tester, inRow('Delivery Date', find.text('Select Date')));
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('Save'));

    final saved = repository.updated.single;
    expect(saved.id, 101);
    expect(saved.customerName, 'Thida');
    expect(saved.expense, 10000);
    expect(saved.servicePrice, 47500);
    expect(saved.status, 'free');
    expect(saved.location, 'delivered');
    expect(saved.deliveryDate, isNotNull);
    expect(saved.brand.target?.name, 'iPhone');
    expect(saved.faults, hasLength(2));
    expect(save().onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  _testApp('unsaved changes are never dropped without asking', (tester) async {
    await pumpScreen(tester, const MainScreen());
    await tap(tester, find.text('1041'));
    await tester.enterText(textField('Customer Name'), 'Thida');
    await tester.pumpAndSettle();

    // Another service, another screen and the close button all ask.
    for (final leave in [
      find.text('1043'),
      find.text('Brand').first,
      find.byTooltip('Close'),
    ]) {
      await tap(tester, leave);
      expect(find.text('Discard changes?'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(find.text('Thida'), findsOneWidget);
    }

    await tap(tester, find.text('1043'));
    await check(tester, 'discard_1440_en');
    await tap(tester, find.text('Discard'));
    expect(find.text('Thida'), findsNothing);
    expect(inDetails(find.text('Invoice ID 1043')), findsOneWidget);
    expect(repository.updated, isEmpty);

    // Without changes it closes at once.
    await tap(tester, find.byTooltip('Close'));
    expect(find.byType(EditServiceItemScreen), findsNothing);
  });

  _testApp('deleting from the details asks first', (tester) async {
    await pumpScreen(tester, const MainScreen(), size: _sizes.first);
    await tap(tester, find.text('1041'));
    await tap(tester, find.text('Delete'));
    await check(tester, 'delete_800_en');
    await tap(tester, find.text('Cancel'));
    expect(find.text('1–24 of 24'), findsOneWidget);

    await tap(tester, find.text('Delete'));
    await tap(tester, find.text('Delete').last);
    expect(find.text('1041'), findsNothing);
    expect(find.text('1–23 of 23'), findsOneWidget);
    expect(find.byType(EditServiceItemScreen), findsNothing);
  });

  _testApp('typing in the toolbar searches, and Reset brings the list back',
      (tester) async {
    await pumpScreen(tester, const MainScreen());
    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }

    await search('Aung');
    expect(find.text('8 results · Aung'), findsOneWidget);
    await search('1050');
    expect(find.text('1 results · 1050'), findsOneWidget);
    // Every sample has this phone number, and each appears once.
    await search('0912');
    expect(find.text('24 results · 0912'), findsOneWidget);
    await search('');
    expect(find.text('Export'), findsNothing);

    await search('Aung');
    await tap(tester, find.text('Reset'));
    expect(find.text('Export'), findsNothing);
    expect(find.text('Aung'), findsNothing);
    expect(find.text('1–24 of 24'), findsOneWidget);
  });

  _testApp('the filters dialog searches, and closing it keeps the results',
      (tester) async {
    await pumpScreen(tester, const MainScreen(), size: _sizes.first);
    await tap(tester, find.byTooltip('More filters'));
    await tester.enterText(textField('Customer Name'), 'Aung');
    await tap(tester, inRow('Error', find.text('None')));
    await tap(tester, find.text('Battery Issue'));
    await check(tester, 'search_filled_800_en');
    await tap(tester, find.widgetWithText(FilledButton, 'Search'));
    expect(find.text('8 results · Aung/Battery Issue'), findsOneWidget);

    await tap(tester, find.byTooltip('More filters'));
    await tap(tester, find.text('Cancel'));
    expect(find.text('8 results · Aung/Battery Issue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _testApp('the details show statuses in Burmese', (tester) async {
    await pumpScreen(tester, const MainScreen(), locale: const Locale('my'));
    await tap(tester, find.text('1041'));
    expect(inDetails(find.text('လုပ်ဆောင်နေ')), findsOneWidget);
  });

  _testApp('the revenue date type survives a change of date mode',
      (tester) async {
    await pumpScreen(tester, const RevenueScreen());
    await tap(tester, find.text('Issue Date'));
    await tap(tester, find.text('Delivery Date'));
    await tap(tester, find.text('From Date - To Date'));
    expect(find.text('Delivery Date'), findsOneWidget);
    await check(tester, 'revenue_range_1440_en');
  });

  _testApp('a brand can be renamed with the Enter key', (tester) async {
    final renamed = <String>[];
    await pumpScreen(tester, const BrandListScreen());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(BrandListScreen)));
    final objectBox = container.read(objectBoxProvider) as MockObjectBox;
    when(objectBox.insertBrand(any)).thenAnswer((call) {
      renamed.add((call.positionalArguments.single as Brand).name);
      return 1;
    });

    await tap(tester, find.byTooltip('Edit').first);
    expect(find.byType(TitledPanel), findsOneWidget);
    await check(tester, 'rename_1440_en');
    await tester.enterText(find.byType(TextFormField), ' Xiaomi ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(renamed, ['Xiaomi']);
    expect(find.text('Xiaomi'), findsOneWidget);
  });
}
