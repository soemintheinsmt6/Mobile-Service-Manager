import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:mobile_service_manager/presentation/widgets/status_breakdown.dart';

void main() {
  Future<void> pump(WidgetTester tester, Map<String, int> counts) =>
      tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatusBreakdown(title: 'Service Status', counts: counts),
        ),
      ));

  testWidgets('shows each count with its share', (tester) async {
    await pump(tester, {'done': 1500, 'in_progress': 499, 'return': 1});

    expect(find.text('1,500'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('<1%'), findsOneWidget);
  });

  testWidgets('shows zeros without shares when there are no services',
      (tester) async {
    await pump(tester, {'done': 0, 'in_progress': 0});

    expect(find.text('0'), findsNWidgets(2));
    expect(find.textContaining('%'), findsNothing);
  });
}
