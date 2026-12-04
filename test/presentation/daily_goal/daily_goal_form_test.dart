import 'package:ensayo/presentation/daily_goal/daily_goal_form.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('tapping the Daily Goal card opens the editor at 60; setting '
      '45 and saving shows "/ 45 min", which survives a restart', (
    tester,
  ) async {
    final session = MockISessionFacade();
    final plan = MockIPlanFacade();
    final metrics = MockIMetricsFacade();
    stubSessionStorage(session);
    stubPlan(plan, []);
    stubMetrics(metrics);
    Finder inCard(String text) => find.descendant(
      of: find.byType(DailyGoalCard),
      matching: find.text(text),
    );

    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await tester.tap(find.byType(DailyGoalCard));
    await tester.pumpAndSettle();

    expect(find.byType(DailyGoalForm), findsOneWidget);
    expect(find.text('60 ${en.dailyGoal.minutesUnit}'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(goalDecrease);
      await tester.pump();
    }
    expect(find.text('45 ${en.dailyGoal.minutesUnit}'), findsOneWidget);
    await tester.tap(goalSave);
    await tester.pumpAndSettle();

    verify(metrics.updateDailyGoal(id: 1, minutes: 45)).called(1);
    expect(find.byType(DailyGoalForm), findsNothing);
    expect(inCard('/ 45 min'), findsOneWidget);

    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    expect(inCard('/ 45 min'), findsOneWidget);
  });
}
