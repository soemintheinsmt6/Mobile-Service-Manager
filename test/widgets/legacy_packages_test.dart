import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/core/utils/alert.dart';
import 'package:mobile_service_manager/core/utils/date_time_picker.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/widgets/legacy_packages.dart';

/// omni_datetime_picker is built on the SDK's old Material library. Without the
/// bridge it throws.
void main() {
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
      home: Scaffold(body: body),
    ));
    await tester.pumpAndSettle();
  }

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
