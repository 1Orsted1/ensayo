import 'package:clock/clock.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/presentation/daily_goal/daily_goal_form.dart';
import 'package:ensayo/presentation/dashboard/home_screen.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/metronome_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/practice_streak_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/quick_start_card.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

/// A finished session on the calendar day [daysAgo] before today, at the
/// current wall-clock time so DST shifts never move it to another day.
SessionSummary _finishedDaysAgo(int daysAgo, {int loggedMinutes = 20}) {
  final now = clock.now();
  return SessionSummary(
    id: daysAgo + 1,
    startedAt: DateTime(
      now.year,
      now.month,
      now.day - daysAgo,
      now.hour,
      now.minute,
    ),
    duration: const Duration(minutes: 30),
    pieceCount: 1,
    loggedMinutes: loggedMinutes,
  );
}

final _hero = find.byType(QuickStartCard);
final _streak = find.byType(PracticeStreak);
final _goal = find.byType(DailyGoalCard);

Finder _in(Finder parent, String text) =>
    find.descendant(of: parent, matching: find.text(text));

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(HomeScreen))).brightness;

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

  Future<void> pumpHome(WidgetTester tester) =>
      pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

  testWidgets('Home shows the brand bar, the hero (eyebrow, title, Start) '
      'and the streak and goal tiles side by side with the stored values', (
    tester,
  ) async {
    stubMetrics(metrics, goal: 90);
    stubSessionStorage(
      session,
      finished: [
        _finishedDaysAgo(0, loggedMinutes: 45),
        _finishedDaysAgo(1),
        _finishedDaysAgo(2),
      ],
    );
    await pumpHome(tester);

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Ensayo')),
      findsOneWidget,
    );
    expect(_in(_hero, en.home.quickStart.eyebrow), findsOneWidget);
    expect(_in(_hero, en.home.quickStart.title), findsOneWidget);
    expect(_in(_hero, en.quickStartCard.startSession), findsOneWidget);

    expect(_in(_streak, '3 days'), findsOneWidget);
    expect(_in(_streak, en.practiceStreak.title), findsOneWidget);
    expect(_in(_goal, '45'), findsOneWidget);
    expect(_in(_goal, '/ 90 min'), findsOneWidget);
    expect(_in(_goal, en.dailyGoal.progress(percent: 50)), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: _goal,
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(ring.value, closeTo(0.5, 0.001));

    // Hero first, then the two stats on one row, then the metronome.
    final heroTop = tester.getTopLeft(_hero).dy;
    final streakBox = tester.getRect(_streak);
    final goalBox = tester.getRect(_goal);
    expect(streakBox.top, greaterThan(heroTop));
    expect(goalBox.top, streakBox.top);
    expect(goalBox.left, greaterThan(streakBox.right));
    await scrollTo(tester, find.byType(MetronomeCard));
    expect(
      tester.getTopLeft(find.byType(MetronomeCard)).dy,
      greaterThan(tester.getBottomLeft(_streak).dy),
    );
  });

  testWidgets('the appearance action in the app bar switches to dark and '
      'back to light', (tester) async {
    await pumpHome(tester);
    expect(_brightness(tester), Brightness.light);

    await tester.tap(find.byIcon(Icons.nightlight_outlined));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.dark);
    expect(find.byIcon(Icons.sunny), findsOneWidget);

    await tester.tap(find.byIcon(Icons.sunny));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.light);
  });

  testWidgets('tapping the goal tile opens the goal editor, and a saved goal '
      'shows on the tile', (tester) async {
    await pumpHome(tester);

    await tester.tap(_goal);
    await tester.pumpAndSettle();
    expect(find.byType(DailyGoalForm), findsOneWidget);
    expect(find.text(en.dailyGoal.editorTitle), findsOneWidget);

    await tester.tap(goalIncrease);
    await tester.pump();
    await tester.tap(goalSave);
    await tester.pumpAndSettle();

    expect(find.byType(DailyGoalForm), findsNothing);
    expect(_in(_goal, '/ 65 min'), findsOneWidget);
  });

  testWidgets('when metrics fail to load, the goal tile says it couldn\'t '
      'load instead of minutes or a percent, and the editor stays closed', (
    tester,
  ) async {
    when(metrics.getMetrics()).thenThrow(Exception('disk I/O error'));
    await pumpHome(tester);

    expect(_in(_goal, en.dailyGoal.loadFailure), findsOneWidget);
    expect(
      find.descendant(of: _goal, matching: find.textContaining(RegExp(r'\d'))),
      findsNothing,
    );
    expect(
      find.descendant(
        of: _goal,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );

    await tester.tap(_goal);
    await tester.pumpAndSettle();
    expect(find.byType(DailyGoalForm), findsNothing);
  });

  // Spec: Session tab starts a session — Home and Session share Start.
  testWidgets('Start in the hero opens Active Session on the Session tab '
      'with the bottom bar visible', (tester) async {
    await pumpHome(tester);

    await tester.tap(
      find.descendant(
        of: _hero,
        matching: find.text(en.quickStartCard.startSession),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(elapsedText, findsOneWidget);
    expect(navBar, findsOneWidget);
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 2);
  });
}
