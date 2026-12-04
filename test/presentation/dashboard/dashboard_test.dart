import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/practice_streak_card.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';

void main() {
  testWidgets('a first run shows Start Session, 0 days and 0 / 60 min, and '
      'Start opens the session page without changing the streak', (
    tester,
  ) async {
    final session = MockISessionFacade();
    final plan = MockIPlanFacade();
    final metrics = MockIMetricsFacade();
    stubSessionStorage(session);
    stubPlan(plan, []);
    stubMetrics(metrics);

    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

    expect(startButton, findsOneWidget);
    expect(resumeButton, findsNothing);
    expect(
      find.descendant(
        of: find.byType(PracticeStreak),
        matching: find.text('0 days'),
      ),
      findsOneWidget,
    );
    final goalCard = find.byType(DailyGoalCard);
    expect(
      find.descendant(of: goalCard, matching: find.text('0')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: goalCard, matching: find.text('/ 60 min')),
      findsOneWidget,
    );

    await startFromDashboard(tester);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(find.text(en.session.live), findsOneWidget);
    expect(textOf(tester, elapsedText), '00:00:00');
    expect(find.text('0 pieces completed'), findsOneWidget);
    // Starting never changes the streak.
    expect(find.widgetWithText(Chip, '0 days'), findsOneWidget);
  });
}
