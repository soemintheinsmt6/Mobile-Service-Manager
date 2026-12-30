import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/data/models/fault.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/widgets/picker_field.dart';

void main() {
  Future<void> pumpField(WidgetTester tester, Widget field,
      {Alignment alignment = Alignment.topCenter}) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Align(
          alignment: alignment,
          child: SizedBox(width: 160, child: field),
        ),
      ),
    ));
  }

  Widget picker(
    List<String> options, {
    String? value,
    bool isClearable = false,
    required ValueChanged<String?> onChanged,
  }) =>
      PickerField<String>(
        options: options,
        value: value,
        labelOf: (option) => option,
        placeholder: 'Pick one',
        isClearable: isClearable,
        onChanged: onChanged,
      );

  testWidgets('picking an option returns it and closes the menu',
      (tester) async {
    String? picked;
    await pumpField(tester,
        picker(['Apple', 'Samsung'], onChanged: (value) => picked = value));
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Samsung'));
    await tester.pumpAndSettle();

    expect(picked, 'Samsung');
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('clicking outside or pressing Escape changes nothing',
      (tester) async {
    var changes = 0;
    await pumpField(tester, picker(['Apple'], onChanged: (_) => changes++));

    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 580));
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);

    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
    expect(changes, 0);
  });

  testWidgets('only a clearable picker offers None', (tester) async {
    final changes = <String?>[];
    await pumpField(
        tester, picker(['Apple'], value: 'Apple', onChanged: changes.add));
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    expect(find.text('None'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await pumpField(
        tester,
        picker(['Apple'],
            value: 'Apple', isClearable: true, onChanged: changes.add));
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();
    expect(changes, [null]);
  });

  testWidgets('a long list can be searched, and Enter picks the first match',
      (tester) async {
    String? picked;
    await pumpField(
        tester,
        picker([for (var i = 1; i <= 40; i++) 'Brand $i'],
            onChanged: (value) => picked = value));
    await tester.tap(find.text('Pick one'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'brand 37');
    await tester.pumpAndSettle();
    expect(find.text('Brand 1'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(picked, 'Brand 37');
  });

  testWidgets('the menu stays inside the window', (tester) async {
    for (final alignment in [Alignment.bottomRight, Alignment.topLeft]) {
      await pumpField(
          tester,
          picker([for (var i = 1; i <= 40; i++) 'Brand $i'], onChanged: (_) {}),
          alignment: alignment);
      await tester.tap(find.text('Pick one'));
      await tester.pumpAndSettle();
      final menu = tester.getRect(find.byType(ListView));
      expect(menu.left, greaterThanOrEqualTo(0));
      expect(menu.top, greaterThanOrEqualTo(0));
      expect(menu.right, lessThanOrEqualTo(800));
      expect(menu.bottom, lessThanOrEqualTo(600));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('several errors can be picked and unpicked', (tester) async {
    var picked = [Fault(id: 1, name: 'Screen')];
    await pumpField(
      tester,
      StatefulBuilder(
        builder: (context, setState) => MultiPickerField<Fault>(
          // Not the same objects as the picked ones, as with the database.
          options: [Fault(id: 1, name: 'Screen'), Fault(id: 2, name: 'Battery')],
          values: picked,
          labelOf: (fault) => fault.name,
          onChanged: (faults) => setState(() => picked = faults),
        ),
      ),
    );
    await tester.tap(find.text('Screen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Battery'));
    await tester.pumpAndSettle();
    expect(find.text('Screen, Battery'), findsOneWidget);

    await tester.tap(find.text('Screen'));
    await tester.pumpAndSettle();
    expect(picked.map((e) => e.name), ['Battery']);
  });
}
