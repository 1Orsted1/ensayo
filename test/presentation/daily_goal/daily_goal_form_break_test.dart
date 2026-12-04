import 'dart:async';

import 'package:ensayo/domain/metrics/metrics_data.dart';
import 'package:ensayo/presentation/daily_goal/daily_goal_form.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:ensayo/presentation/session/widgets/session_goal_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

String _minutes(int value) => '$value ${en.dailyGoal.minutesUnit}';

void main() {
  late MockISessionFacade session;
  late MockIPlanFacade plan;
  late MockIMetricsFacade metrics;

  setUp(() {
    session = MockISessionFacade();
    plan = MockIPlanFacade();
    metrics = MockIMetricsFacade();
    stubSessionStorage(session);
    stubPlan(plan, []);
    stubMetrics(metrics);
  });

  Finder inCard(String text) => find.descendant(
    of: find.byType(DailyGoalCard, skipOffstage: false),
    matching: find.text(text, skipOffstage: false),
    skipOffstage: false,
  );

  Future<void> openEditor(WidgetTester tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await tester.tap(find.byType(DailyGoalCard));
    await tester.pumpAndSettle();
  }

  testWidgets('+ at 240 stays at 240 and saves 240', (tester) async {
    stubMetrics(metrics, goal: 240);
    await openEditor(tester);

    await tester.tap(goalIncrease);
    await tester.pump();
    expect(find.text(_minutes(240)), findsOneWidget);
    await tester.tap(goalSave);
    await tester.pumpAndSettle();

    verify(metrics.updateDailyGoal(id: 1, minutes: 240)).called(1);
  });

  testWidgets('− at 5 stays at 5 and saves 5', (tester) async {
    stubMetrics(metrics, goal: 5);
    await openEditor(tester);

    await tester.tap(goalDecrease);
    await tester.pump();
    expect(find.text(_minutes(5)), findsOneWidget);
    await tester.tap(goalSave);
    await tester.pumpAndSettle();

    verify(metrics.updateDailyGoal(id: 1, minutes: 5)).called(1);
  });

  testWidgets('changing the value and dismissing the editor saves nothing', (
    tester,
  ) async {
    await openEditor(tester);

    await tester.tap(goalIncrease);
    await tester.tap(goalIncrease);
    await tester.pump();
    expect(find.text(_minutes(70)), findsOneWidget);
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();

    expect(find.byType(DailyGoalForm), findsNothing);
    verifyNever(
      metrics.updateDailyGoal(id: anyNamed('id'), minutes: anyNamed('minutes')),
    );
    expect(inCard('/ 60 min'), findsOneWidget);

    // Reopening starts from the saved goal, not the dismissed draft.
    await tester.tap(find.byType(DailyGoalCard));
    await tester.pumpAndSettle();
    expect(find.text(_minutes(60)), findsOneWidget);
  });

  testWidgets('a failed save keeps the editor open with a calm message and '
      'the old goal on the card', (tester) async {
    await openEditor(tester);
    when(
      metrics.updateDailyGoal(id: anyNamed('id'), minutes: anyNamed('minutes')),
    ).thenThrow(Exception('disk I/O error'));

    await tester.tap(goalDecrease);
    await tester.pump();
    await tester.tap(goalSave);
    await tester.pumpAndSettle();

    expect(find.byType(DailyGoalForm), findsOneWidget);
    expect(find.text(en.dailyGoal.saveFailure), findsOneWidget);
    expect(find.text(_minutes(55)), findsOneWidget);
    expect(inCard('/ 60 min'), findsOneWidget);

    // Storage recovers: Save again succeeds and closes.
    when(
      metrics.updateDailyGoal(id: anyNamed('id'), minutes: anyNamed('minutes')),
    ).thenAnswer((_) async => const MetricsData(id: 1, dailyGoalInMinutes: 55));
    await tester.tap(goalSave);
    await tester.pumpAndSettle();
    expect(find.byType(DailyGoalForm), findsNothing);
    expect(inCard('/ 55 min'), findsOneWidget);
  });

  testWidgets('a double tap on Save writes once', (tester) async {
    await openEditor(tester);
    final pending = Completer<MetricsData>();
    when(
      metrics.updateDailyGoal(id: anyNamed('id'), minutes: anyNamed('minutes')),
    ).thenAnswer((_) => pending.future);

    await tester.tap(goalSave);
    await tester.tap(goalSave);
    await tester.pump();
    pending.complete(const MetricsData(id: 1, dailyGoalInMinutes: 60));
    await tester.pumpAndSettle();

    verify(
      metrics.updateDailyGoal(id: anyNamed('id'), minutes: anyNamed('minutes')),
    ).called(1);
    expect(find.byType(DailyGoalForm), findsNothing);
  });

  testWidgets('changing the goal to 30 during a session updates the session '
      'page and the Dashboard, and the session keeps running', (tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);

    await tester.tap(find.byType(SessionGoalRow));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await tester.tap(goalDecrease);
      await tester.pump();
    }
    await tester.tap(goalSave);
    await tester.pumpAndSettle();

    verify(metrics.updateDailyGoal(id: 1, minutes: 30)).called(1);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SessionGoalRow),
        matching: find.text('0 / 30 min'),
      ),
      findsOneWidget,
    );
    expect(inCard('/ 30 min'), findsOneWidget);
    final before = textOf(tester, elapsedText);
    await tester.pump(const Duration(seconds: 2));
    expect(textOf(tester, elapsedText), isNot(before));
    verifyNever(session.finishSession(any, any));
  });
}
