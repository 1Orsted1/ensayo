import 'dart:async';

import 'package:clock/clock.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/practice_streak_card.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

SessionSummary _finished(
  DateTime startedAt, {
  int id = 1,
  int loggedMinutes = 20,
  Duration duration = const Duration(minutes: 30),
}) => SessionSummary(
  id: id,
  startedAt: startedAt,
  duration: duration,
  pieceCount: 1,
  loggedMinutes: loggedMinutes,
);

Finder _inStreak(String text) =>
    find.descendant(of: find.byType(PracticeStreak), matching: find.text(text));

Finder _inGoal(String text) =>
    find.descendant(of: find.byType(DailyGoalCard), matching: find.text(text));

// V2 draws the goal as a ring; the assertions on its value are unchanged.
double? _goalBar(WidgetTester tester) => tester
    .widget<CircularProgressIndicator>(
      find.descendant(
        of: find.byType(DailyGoalCard),
        matching: find.byType(CircularProgressIndicator),
      ),
    )
    .value;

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

  Future<void> pumpDashboard(WidgetTester tester) =>
      pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

  testWidgets('a double tap on Start creates one session and opens one '
      'session page', (tester) async {
    final store = stubSessionStorage(session);
    final pending = Completer<void>();
    when(session.startSession(any)).thenAnswer((invocation) async {
      await pending.future;
      return store.unfinished = PracticeSession(
        id: 1,
        startedAt: invocation.positionalArguments[0] as DateTime,
      );
    });
    await pumpDashboard(tester);

    await tester.tap(startButton);
    await tester.tap(startButton);
    await tester.pump();
    pending.complete();
    await tester.pumpAndSettle();

    verify(session.startSession(any)).called(1);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('leave-finish-button')));
    await tester.pumpAndSettle();
    // A second stacked page would still be showing here.
    expect(find.byType(ActiveSessionScreen), findsNothing);
  });

  testWidgets('a failed start keeps the user on the Dashboard with a calm '
      'message', (tester) async {
    when(session.startSession(any)).thenThrow(Exception('disk I/O error'));
    await pumpDashboard(tester);

    await tester.tap(startButton);
    await tester.pumpAndSettle();

    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(find.text(en.session.failure.start), findsOneWidget);
    expect(startButton, findsOneWidget);
  });

  testWidgets('an in-progress session after a restart shows Resume Session, '
      'which reopens it without starting another', (tester) async {
    final store = stubSessionStorage(session);
    store.unfinished = PracticeSession(
      id: 5,
      startedAt: clock.now().subtract(const Duration(minutes: 10)),
    );
    await pumpDashboard(tester);

    expect(resumeButton, findsOneWidget);
    expect(startButton, findsNothing);
    await tester.tap(resumeButton);
    await tester.pumpAndSettle();

    verifyNever(session.startSession(any));
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(textOf(tester, elapsedText), startsWith('00:10:0'));
  });

  testWidgets('practice today, yesterday and the day before reads 3 days; '
      'a single day reads "1 day", never "1 days"', (tester) async {
    final now = clock.now();
    stubSessionStorage(
      session,
      finished: [
        _finished(now, id: 3),
        _finished(now.subtract(const Duration(days: 1)), id: 2),
        _finished(now.subtract(const Duration(days: 2)), id: 1),
      ],
    );
    await pumpDashboard(tester);
    expect(_inStreak('3 days'), findsOneWidget);

    stubSessionStorage(session, finished: [_finished(now)]);
    await pumpDashboard(tester);
    expect(_inStreak('1 day'), findsOneWidget);
    expect(_inStreak('1 days'), findsNothing);
  });

  testWidgets('a failed read shows a quiet "couldn\'t load" note instead of '
      'a streak number', (tester) async {
    when(session.getFinishedSessions()).thenThrow(Exception('disk I/O error'));
    await pumpDashboard(tester);

    expect(_inStreak(en.practiceStreak.loadFailure), findsOneWidget);
    expect(_inStreak('0 days'), findsNothing);
  });

  testWidgets('a goal of 30 with 45 minutes logged today reads 45 / 30 with '
      'a full bar, not an overflowing one', (tester) async {
    stubMetrics(metrics, goal: 30);
    stubSessionStorage(
      session,
      finished: [_finished(clock.now(), loggedMinutes: 45)],
    );
    await pumpDashboard(tester);

    expect(_inGoal('45'), findsOneWidget);
    expect(_inGoal('/ 30 min'), findsOneWidget);
    expect(_goalBar(tester), 1.0);
  });

  testWidgets('only logged piece minutes from sessions started today count: '
      'yesterday and unlogged time are left out', (tester) async {
    final now = clock.now();
    stubSessionStorage(
      session,
      finished: [
        _finished(
          now,
          id: 2,
          loggedMinutes: 15,
          duration: const Duration(minutes: 40),
        ),
        _finished(
          now.subtract(const Duration(days: 1)),
          id: 1,
          loggedMinutes: 40,
        ),
      ],
    );
    await pumpDashboard(tester);

    expect(_inGoal('15'), findsOneWidget);
    expect(_inGoal('/ 60 min'), findsOneWidget);
    expect(_goalBar(tester), closeTo(0.25, 0.001));
  });

  testWidgets('finishing the first session of the day turns a 2-day streak '
      'into 3 days without a restart', (tester) async {
    final now = clock.now();
    stubSessionStorage(
      session,
      finished: [
        _finished(now.subtract(const Duration(days: 1)), id: 8),
        _finished(now.subtract(const Duration(days: 2)), id: 7),
      ],
    );
    await pumpDashboard(tester);
    expect(_inStreak('2 days'), findsOneWidget);

    await startFromDashboard(tester);
    await tapVisible(tester, finishButton);

    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(_inStreak('3 days'), findsOneWidget);
  });
}
