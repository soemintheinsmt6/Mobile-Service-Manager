import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/presentation/widgets/segmented_control.dart';

void main() {
  late List<int> changes;

  Future<void> pump(WidgetTester tester) async {
    changes = [];
    var selected = 1;
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: StatefulBuilder(
          builder: (context, setState) => SegmentedControl(
            segments: const {1: 'One', 2: 'A longer two'},
            selected: selected,
            onChanged: (value) {
              changes.add(value);
              setState(() => selected = value);
            },
          ),
        ),
      ),
    ));
  }

  testWidgets('reports only a changed choice', (tester) async {
    await pump(tester);

    await tester.tap(find.text('One'));
    expect(changes, isEmpty);

    await tester.tap(find.text('A longer two'));
    await tester.pumpAndSettle();
    expect(changes, [2]);
  });

  testWidgets('works from the keyboard', (tester) async {
    await pump(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changes, [2]);
  });

  testWidgets('keeps its width when the choice changes', (tester) async {
    await pump(tester);
    final size = tester.getSize(find.byType(SegmentedControl<int>));

    await tester.tap(find.text('A longer two'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SegmentedControl<int>)), size);
  });
}
