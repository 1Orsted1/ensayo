import 'package:clock/clock.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/dashboard/home_screen.dart';
import 'package:ensayo/presentation/dashboard/progress_screen.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/plan/plan_screen.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

const _nocturne = Piece(id: 1, title: 'Nocturne', targetBpm: 72);
const _etude = Piece(id: 2, title: 'Etude');

Finder _tab(String label) =>
    find.descendant(of: navBar, matching: find.text(label));

int _selectedTab(WidgetTester tester) =>
    tester.widget<NavigationBar>(navBar).selectedIndex;

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(_tab(label));
  await tester.pumpAndSettle();
}

void main() {
  late MockISessionFacade session;
  late MockIPlanFacade plan;
  late MockIMetricsFacade metrics;
  late SessionStore store;

  setUp(() {
    session = MockISessionFacade();
    plan = MockIPlanFacade();
    metrics = MockIMetricsFacade();
    store = stubSessionStorage(session);
    stubPlan(plan, [_nocturne, _etude]);
    stubMetrics(metrics);
  });

  Future<void> pumpApp(WidgetTester tester) =>
      pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

  // Spec: V2 bottom bar tabs.
  testWidgets('each of the four tabs opens its own screen and is the one '
      'highlighted', (tester) async {
    await pumpApp(tester);
    expect(_selectedTab(tester), 0);

    for (final (label, index, screen) in [
      (en.nav.plan, 1, PlanScreen),
      (en.nav.session, 2, ActiveSessionScreen),
      (en.nav.progress, 3, ProgressScreen),
      (en.nav.home, 0, HomeScreen),
    ]) {
      await _openTab(tester, label);
      expect(_selectedTab(tester), index, reason: label);
      expect(find.byType(screen), findsOneWidget, reason: label);
      expect(navBar, findsOneWidget, reason: label);
    }
  });

  // Spec: Session tab starts a session — Idle Session tab.
  testWidgets('the idle Session tab offers Start Session and creates no '
      'session or timer until it is tapped', (tester) async {
    await pumpApp(tester);

    await _openTab(tester, en.nav.session);
    await tester.pump(const Duration(minutes: 2));

    expect(startButton, findsOneWidget);
    expect(elapsedText, findsNothing);
    expect(finishButton, findsNothing);
    verifyNever(session.startSession(any));

    // Leaving and coming back is still not a start.
    await _openTab(tester, en.nav.home);
    await _openTab(tester, en.nav.session);
    expect(startButton, findsOneWidget);
    verifyNever(session.startSession(any));
  });

  // Spec: Session tab starts a session — Start from Session tab.
  testWidgets('Start Session on the Session tab starts one session with the '
      'bar visible, the timer running and Session highlighted', (tester) async {
    await pumpApp(tester);
    await _openTab(tester, en.nav.session);

    await tester.tap(startButton);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    verify(session.startSession(any)).called(1);
    expect(textOf(tester, elapsedText), '00:00:05');
    expect(find.text('PIECE 1 OF 2'), findsOneWidget);
    expect(navBar, findsOneWidget);
    expect(_selectedTab(tester), 2);
  });

  // Spec: Session tab resumes active practice — Resume after switching tabs.
  testWidgets('ten minutes in, switching to Plan and back to Session shows '
      'the same session with its timer and logger input intact', (
    tester,
  ) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    final startedAt = store.unfinished!.startedAt;
    await tester.pump(const Duration(minutes: 10));
    await tapVisible(tester, moodChip('inspired'));
    await tester.enterText(noteField, 'Left hand only');
    await tester.enterText(tempoField, '66');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await _openTab(tester, en.nav.plan);
    expect(find.byType(PlanScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 20));
    await _openTab(tester, en.nav.session);

    verify(session.startSession(any)).called(1);
    expect(store.unfinished!.startedAt, startedAt);
    await scrollTo(tester, elapsedText);
    expect(textOf(tester, elapsedText), startsWith('00:10:'));
    await scrollTo(tester, noteField);
    expect(tester.widget<ChoiceChip>(moodChip('inspired')).selected, isTrue);
    expect(fieldText(tester, noteField), 'Left hand only');
    expect(fieldText(tester, tempoField), '66');
  });

  // Spec: Home and Session use the same Start/Resume behavior.
  testWidgets('while a session runs, Home offers Resume and it opens the '
      'Session tab on the same session', (tester) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 3));
    await tapVisible(tester, logButton);
    expect(find.text('PIECE 2 OF 2'), findsOneWidget);

    await _openTab(tester, en.nav.home);
    expect(resumeButton, findsOneWidget);
    expect(startButton, findsNothing);
    await tester.tap(resumeButton);
    await tester.pumpAndSettle();

    verify(session.startSession(any)).called(1);
    expect(_selectedTab(tester), 2);
    expect(find.text('PIECE 2 OF 2'), findsOneWidget);
    await scrollTo(tester, elapsedText);
    expect(find.text('1 piece completed'), findsOneWidget);
  });

  // Spec: Session tab resumes active practice — interruption or restart.
  testWidgets('after a restart, selecting Session resumes the unfinished '
      'session from its original start time', (tester) async {
    final now = clock.now();
    store.unfinished = PracticeSession(
      id: 4,
      startedAt: now.subtract(const Duration(minutes: 10)),
    );

    await pumpApp(tester);
    expect(_selectedTab(tester), 0);
    await _openTab(tester, en.nav.session);

    verifyNever(session.startSession(any));
    expect(textOf(tester, elapsedText), startsWith('00:10:0'));
    expect(finishButton, findsOneWidget);
    expect(_selectedTab(tester), 2);
  });

  // Spec: Finish or discard; Finish refreshes Progress logs.
  testWidgets('finishing returns Home, and Progress lists the new session '
      'above older ones', (tester) async {
    stubSessionStorage(
      session,
      finished: [
        SessionSummary(
          id: 9,
          startedAt: clock.now().subtract(const Duration(days: 2)),
          duration: const Duration(minutes: 30),
          pieceCount: 1,
          loggedMinutes: 20,
        ),
      ],
    );
    await pumpApp(tester);
    await startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 12));
    await tapVisible(tester, logButton);
    await tapVisible(tester, finishButton);

    expect(_selectedTab(tester), 0);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(appRouter.state.uri.path, '/home');

    await _openTab(tester, en.nav.progress);
    final newest = find.byKey(const ValueKey('session-log-1'));
    final older = find.byKey(const ValueKey('session-log-9'));
    expect(newest, findsOneWidget);
    expect(older, findsOneWidget);
    expect(tester.getTopLeft(newest).dy, lessThan(tester.getTopLeft(older).dy));
  });

  testWidgets('discarding returns Home and the session never reaches '
      'Progress', (tester) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    await tapVisible(tester, logButton);

    await tester.tap(closeButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('leave-discard-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('discard-confirm-button')));
    await tester.pumpAndSettle();

    verify(session.discardSession(1)).called(1);
    expect(_selectedTab(tester), 0);
    expect(startButton, findsOneWidget);

    await _openTab(tester, en.nav.progress);
    expect(find.byKey(const ValueKey('session-log-1')), findsNothing);
    expect(find.text(en.logs.empty), findsOneWidget);
  });

  // Spec: V2 navigation does not add a summary flow.
  testWidgets('finishing shows no summary page: Home is the only page, and '
      'the Session tab is back to its start entry', (tester) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 5));
    await tapVisible(tester, finishButton);

    expect(appRouter.state.uri.path, '/home');
    expect(find.byType(HomeScreen), findsOneWidget);
    // Nothing was pushed over Home or the shell.
    expect(find.byType(BackButton), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      find.textContaining(RegExp('summary|recap', caseSensitive: false)),
      findsNothing,
    );

    await _openTab(tester, en.nav.session);
    expect(startButton, findsOneWidget);
    expect(elapsedText, findsNothing);

    // The saved session is reachable through Progress/Logs.
    await _openTab(tester, en.nav.progress);
    expect(
      find.descendant(
        of: find.byType(LogsScreen),
        matching: find.byKey(const ValueKey('session-log-1')),
      ),
      findsOneWidget,
    );
  });
}
