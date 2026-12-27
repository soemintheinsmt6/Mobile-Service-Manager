import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/constants/app_colors.dart';
import 'package:mobile_service_manager/core/utils/alert.dart';
import 'package:mobile_service_manager/core/utils/date_time_picker.dart';
import 'package:mobile_service_manager/data/models/fault.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/widgets/legacy_packages.dart';
import 'package:mobile_service_manager/presentation/widgets/text_fields/custom_drop_down_text_field.dart';
import 'package:mobile_service_manager/presentation/widgets/text_fields/custom_multi_select_drop_down_text_field.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

/// dropdown_textfield, omni_datetime_picker and rflutter_alert are built on the
/// SDK's old Material library. Without the bridge and LegacyMaterial they throw.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    // Load the bundled fonts first; one arriving later fails a finished test.
    await GoogleFonts.pendingFonts([
      GoogleFonts.montserrat(),
      GoogleFonts.montserrat(fontWeight: FontWeight.w500),
      GoogleFonts.montserrat(fontWeight: FontWeight.w700),
    ]);
  });

  Future<void> pumpApp(WidgetTester tester, Widget body,
      {Locale locale = const Locale('en')}) async {
    // The app's minimum window size.
    tester.view.physicalSize = const Size(800, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => LegacyPackageBridge(child: child!),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: AppColors.hintColor),
        ),
      ),
      home: Scaffold(body: body),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the dropdown opens, keeps the hint colour and returns a value',
      (tester) async {
    Object? picked;
    await pumpApp(
      tester,
      CustomDropDownTextField(
        title: 'Brand',
        showTitle: false,
        dropDownList: const [
          DropDownValueModel(name: 'Apple', value: 1),
          DropDownValueModel(name: 'Samsung', value: 2),
        ],
        onChanged: (item) => picked = item.value,
      ),
    );
    expect(tester.widget<Text>(find.text('Brand')).style?.color,
        AppColors.hintColor);
    await tester.tap(find.byType(DropDownTextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Samsung').last);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(picked, 2);
  });

  testWidgets('the error multi-select returns the picked errors',
      (tester) async {
    final controller = MultiSelectController<Fault>();
    addTearDown(controller.dispose);
    List<Fault>? picked;
    await pumpApp(
      tester,
      CustomMultiSelectDropDownTextField(
        title: 'Error',
        showTitle: false,
        controller: controller,
        items: [
          DropdownItem(label: 'Screen', value: Fault(name: 'Screen')),
          DropdownItem(label: 'Battery', value: Fault(name: 'Battery')),
        ],
        onChanged: (faults) => picked = faults,
      ),
    );
    await tester.tap(find.text('Error'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Battery'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(picked?.map((f) => f.name), ['Battery']);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the date picker returns a date in $locale', (tester) async {
      final initial = DateTime(2026, 5, 4);
      DateTime? picked;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showDateTimePicker(
              context,
              initialDate: initial,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
            ),
            child: const Text('Pick'),
          ),
        ),
        locale: locale,
      );
      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The picker is always in English.
      expect(find.text('May 2026'), findsOneWidget);
      await tester.tap(find.text('12'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(DateUtils.dateOnly(picked!), DateTime(2026, 5, 12));
    });
  }

  testWidgets('the delete alert returns true only for Delete', (tester) async {
    final results = <Object?>[];
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await showDeleteAlert(context)),
          child: const Text('Open'),
        ),
      ),
    );
    for (final button in ['Cancel', 'Delete']) {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
          find.text('Are you sure you want to delete this?'), findsOneWidget);
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
    expect(results, [null, true]);
  });
}
