import 'dart:async';

import 'package:clock/clock.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/dashboard/progress_screen.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/v2_fonts.dart';

const _nocturne = Piece(id: 1, title: 'Nocturne');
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
  final storageError = Exception('disk I/O error');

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

  /// Holds the next start until the returned completer is completed.
  Completer<void> holdStart() {
    final pending = Completer<void>();
    when(session.startSession(any)).thenAnswer((invocation) async {
      await pending.future;
      return store.unfinished ??= PracticeSession(
        id: store.nextId++,
        startedAt: invocation.positionalArguments[0] as DateTime,
      );
    });
    return pending;
  }

  // Spec: Double tap or start failure.
  for (final fromSessionTab in [false, true]) {
    final where = fromSessionTab ? 'the Session tab' : 'Home';

    testWidgets('a double tap on Start on $where creates one session and '
        'lands on the Session tab once', (tester) async {
      await pumpApp(tester);
      if (fromSessionTab) await _openTab(tester, en.nav.session);
      final pending = holdStart();

      await tester.tap(startButton);
      await tester.pump();
      await tester.tap(startButton, warnIfMissed: false);
      await tester.pump();
      pending.complete();
      await tester.pumpAndSettle();

      verify(session.startSession(any)).called(1);
      expect(_selectedTab(tester), 2);
      expect(elapsedText, findsOneWidget);
      expect(store.nextId, 2);
    });

    testWidgets('a start the storage rejects on $where shows one retryable '
        'message, creates nothing and stays on that tab', (tester) async {
      await pumpApp(tester);
      if (fromSessionTab) await _openTab(tester, en.nav.session);
      final tab = _selectedTab(tester);
      when(session.startSession(any)).thenThrow(storageError);

      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(en.session.failure.start), findsOneWidget);
      expect(_selectedTab(tester), tab);
      expect(elapsedText, findsNothing);
      expect(store.unfinished, isNull);
      expect(startButton, findsOneWidget);

      // Retrying the same button works once storage recovers.
      stubSessionStorage(session);
      await tester.tap(startButton);
      await tester.pumpAndSettle();
      expect(_selectedTab(tester), 2);
      expect(elapsedText, findsOneWidget);
    });
  }

  testWidgets('a second failed start shows the message again, still once', (
    tester,
  ) async {
    await pumpApp(tester);
    when(session.startSession(any)).thenThrow(storageError);

    for (var i = 0; i < 2; i++) {
      await tester.tap(startButton);
      await tester.pumpAndSettle();
      expect(find.text(en.session.failure.start), findsOneWidget);
      // Let the snackbar leave before the next try.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }
    verify(session.startSession(any)).called(2);
    expect(_selectedTab(tester), 0);
  });

  testWidgets('switching tabs while a start is still saving still lands on '
      'the new session once it is saved', (tester) async {
    await pumpApp(tester);
    final pending = holdStart();

    await tester.tap(startButton);
    await tester.pump();
    await _openTab(tester, en.nav.plan);
    pending.complete();
    await tester.pumpAndSettle();

    verify(session.startSession(any)).called(1);
    expect(_selectedTab(tester), 2);
    expect(elapsedText, findsOneWidget);
  });

  testWidgets('Back on the idle Session tab asks nothing and starts, '
      'finishes or discards nothing', (tester) async {
    await pumpApp(tester);
    await _openTab(tester, en.nav.session);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(en.session.leave.title), findsNothing);
    verifyNever(session.startSession(any));
    verifyNever(session.finishSession(any, any));
    verifyNever(session.discardSession(any));
  });

  testWidgets('tapping the Session tab again while practicing keeps the '
      'logger input and the timer', (tester) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 4));
    await tester.enterText(noteField, 'Slow practice');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      await _openTab(tester, en.nav.session);
    }

    expect(fieldText(tester, noteField), 'Slow practice');
    await scrollTo(tester, elapsedText);
    expect(textOf(tester, elapsedText), startsWith('00:04:'));
    verify(session.startSession(any)).called(1);
  });

  // Spec: Resume after interruption or restart — subject to the stale rule.
  testWidgets('a session left open past the stale limit with nothing logged '
      'is not resumed: Session shows Start and starts a fresh one', (
    tester,
  ) async {
    store.unfinished = PracticeSession(
      id: 4,
      startedAt: clock.now().subtract(const Duration(hours: 13)),
    );

    await pumpApp(tester);
    await _openTab(tester, en.nav.session);

    verify(session.discardSession(4)).called(1);
    expect(elapsedText, findsNothing);
    expect(startButton, findsOneWidget);

    await tester.tap(startButton);
    await tester.pumpAndSettle();
    expect(textOf(tester, elapsedText), '00:00:00');
  });

  testWidgets('a restart on the Session tab while practicing comes back on '
      'Home with Resume, then Session shows the same timer', (tester) async {
    await pumpApp(tester);
    await _openTab(tester, en.nav.session);
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 7));

    await pumpApp(tester);
    expect(_selectedTab(tester), 0);
    expect(resumeButton, findsOneWidget);
    await _openTab(tester, en.nav.session);

    verify(session.startSession(any)).called(1);
    expect(textOf(tester, elapsedText), startsWith('00:07:'));
  });

  // Spec: Finish refreshes Progress logs, with Progress already loaded.
  testWidgets('Progress opened before practicing shows the finished session '
      'afterwards without a restart', (tester) async {
    await pumpApp(tester);
    await _openTab(tester, en.nav.progress);
    expect(find.text(en.logs.empty), findsOneWidget);

    await _openTab(tester, en.nav.session);
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 9));
    await tapVisible(tester, logButton);
    await tapVisible(tester, finishButton);
    expect(_selectedTab(tester), 0);

    await _openTab(tester, en.nav.progress);
    expect(find.text(en.logs.empty), findsNothing);
    expect(find.byKey(const ValueKey('session-log-1')), findsOneWidget);
  });

  testWidgets('a failed finish keeps the session on the Session tab and '
      'nothing reaches Progress', (tester) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    when(session.finishSession(any, any)).thenThrow(storageError);

    await tapVisible(tester, finishButton);

    expect(_selectedTab(tester), 2);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(finishButton, findsOneWidget);
    await _openTab(tester, en.nav.progress);
    expect(find.text(en.logs.empty), findsOneWidget);
  });

  testWidgets('/session while a session runs shows that session, not a '
      'new one', (tester) async {
    await pumpApp(tester);
    await startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 2));
    await _openTab(tester, en.nav.home);

    appRouter.go('/session');
    await tester.pumpAndSettle();

    verify(session.startSession(any)).called(1);
    expect(_selectedTab(tester), 2);
    expect(textOf(tester, elapsedText), startsWith('00:02:'));
  });

  // Spec: Responsive and localized presentation.
  group('Spanish at 320 pt with text x1.3', () {
    setUpAll(loadV2Fonts);

    Future<Translations> mountSpanish(WidgetTester tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester);
      tester.view.physicalSize = const Size(320 * 3, 2532);
      await tester.pumpAndSettle();
      return AppLocale.es.buildSync();
    }

    Future<List<String>> collectErrors(Future<void> Function() body) async {
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await body();
      } finally {
        FlutterError.onError = previous;
      }
      return [for (final e in errors) e.exceptionAsString()];
    }

    testWidgets('the idle Session tab fits and its Start still works', (
      tester,
    ) async {
      late Translations es;
      final errors = await collectErrors(() async {
        es = await mountSpanish(tester);
        await _openTab(tester, es.nav.session);
      });

      expect(errors, isEmpty);
      final start = find.text(es.quickStartCard.startSession);
      expect(start.hitTestable(), findsOneWidget);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(elapsedText, findsOneWidget);
      expect(_selectedTab(tester), 2);
    });

    testWidgets('Progress fits empty and with finished sessions', (
      tester,
    ) async {
      late Translations es;
      final errors = await collectErrors(() async {
        es = await mountSpanish(tester);
        await _openTab(tester, es.nav.progress);
        expect(find.text(es.logs.empty), findsOneWidget);

        await _openTab(tester, es.nav.session);
        await tester.tap(find.text(es.quickStartCard.startSession));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(hours: 2, minutes: 15));
        await tapVisible(tester, logButton);
        await tapVisible(tester, finishButton);
        await _openTab(tester, es.nav.progress);
      });

      expect(errors, isEmpty);
      expect(find.byType(ProgressScreen), findsOneWidget);
      expect(find.text(es.progress.title), findsWidgets);
      expect(find.text(es.logs.title), findsOneWidget);
      expect(
        find.byKey(const ValueKey('session-log-1')).hitTestable(),
        findsOneWidget,
      );
    });
  });
}
