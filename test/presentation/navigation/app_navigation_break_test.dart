import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/plan/piece_form.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart' as app;
import '../../helpers/logs_widget_harness.dart';

void main() {
  late MockISessionFacade facade;

  setUp(() {
    facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(5, [savedLog(1, sessionId: 5)]),
    ]);
  });

  for (final malformed in ['abc', '0', '-1', '+5', '5.0', '5abc', '%20']) {
    testWidgets('/logs/$malformed returns to the Logs list with no editor', (
      tester,
    ) async {
      final app = await pumpLogsApp(
        tester,
        facade,
        initialLocation: '/logs/$malformed',
      );

      expect(currentPath(app.router), '/logs');
      expect(find.byType(LogsScreen), findsOneWidget);
      expect(find.byType(SessionLogDetailScreen), findsNothing);
      expect(find.byType(PieceMoodForm), findsNothing);
      expect(anyEditButton, findsNothing);
      verifyNever(facade.getFinishedSessionDetails(any));
    });
  }

  testWidgets('navigating to a malformed id from inside the app also lands '
      'on the list', (tester) async {
    final app = await pumpLogsApp(tester, facade);

    app.router.go('/logs/abc');
    await tester.pumpAndSettle();

    expect(currentPath(app.router), '/logs');
    expect(find.byType(SessionLogDetailScreen), findsNothing);
  });

  testWidgets('a deep link to a missing or unfinished session shows '
      'unavailable, and Back lands on the Logs list', (tester) async {
    // The facade reports null for missing, discarded and in-progress ids.
    final app = await pumpLogsApp(tester, facade, initialLocation: '/logs/99');

    expect(
      find.byKey(const ValueKey('session-detail-unavailable')),
      findsOneWidget,
    );
    expect(anyEditButton, findsNothing);
    verify(facade.getFinishedSessionDetails(99)).called(1);

    await tester.tap(find.byKey(const ValueKey('session-detail-back')));
    await tester.pumpAndSettle();

    expect(currentPath(app.router), '/logs');
    expect(find.byType(LogsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('session-log-5')), findsOneWidget);
  });

  testWidgets('opening one session, going back and opening it again starts '
      'a fresh load each time', (tester) async {
    await pumpLogsApp(tester, facade);
    final card = find.byKey(const ValueKey('session-log-5'));

    for (var i = 0; i < 2; i++) {
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(pieceLog(1), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    verify(facade.getFinishedSessionDetails(5)).called(2);
    expect(find.byType(LogsScreen), findsOneWidget);
  });

  group('app shell', () {
    late app.MockISessionFacade session;
    late app.MockIPlanFacade plan;
    late app.MockIMetricsFacade metrics;

    setUp(() {
      session = app.MockISessionFacade();
      plan = app.MockIPlanFacade();
      metrics = app.MockIMetricsFacade();
      app.stubSessionStorage(session);
      app.stubPlan(plan, []);
      app.stubMetrics(metrics);
    });

    Future<void> pumpShell(WidgetTester tester) => app.pumpEnsayoApp(
      tester,
      session: session,
      plan: plan,
      metrics: metrics,
    );

    // Session is a tab now: with nothing running the link shows its idle
    // start entry and never starts a session by itself.
    testWidgets('a deep link to /session with no session in progress shows '
        'the idle Session tab with the bar and starts nothing', (tester) async {
      await pumpShell(tester);

      appRouter.go('/session');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 1));

      expect(find.byType(ActiveSessionScreen), findsOneWidget);
      expect(app.startButton, findsOneWidget);
      expect(app.elapsedText, findsNothing);
      expect(app.navBar, findsOneWidget);
      expect(tester.widget<NavigationBar>(app.navBar).selectedIndex, 2);
      expect(appRouter.state.uri.path, '/session');
      verifyNever(session.startSession(any));
    });

    testWidgets('the Add Piece form opened in Plan is still open after '
        'switching to Progress and back', (tester) async {
      await pumpShell(tester);

      await tester.tap(find.text(en.nav.plan));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(PieceForm), findsOneWidget);

      await tester.tap(
        find.descendant(of: app.navBar, matching: find.text(en.nav.progress)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LogsScreen), findsOneWidget);
      expect(tester.widget<NavigationBar>(app.navBar).selectedIndex, 3);

      await tester.tap(find.text(en.nav.plan));
      await tester.pumpAndSettle();
      expect(find.byType(PieceForm), findsOneWidget);
    });

    Future<void> pumpInSpanish(WidgetTester tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
      await pumpShell(tester);
    }

    testWidgets('with a Spanish device the tab labels are in Spanish', (
      tester,
    ) async {
      // F.3: the Dashboard's metronome row overflows in Spanish; that is
      // checked on its own below, so only the tab labels are judged here.
      final layoutErrors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = layoutErrors.add;
      try {
        await pumpInSpanish(tester);
      } finally {
        FlutterError.onError = previousOnError;
      }
      final es = AppLocale.es.buildSync();

      final labels = tester
          .widget<NavigationBar>(app.navBar)
          .destinations
          .map((d) => (d as NavigationDestination).label);
      expect(labels, [
        es.nav.home,
        es.nav.plan,
        es.nav.session,
        es.nav.progress,
      ]);
      expect(labels, isNot(contains(en.nav.home)));
      expect(labels, isNot(contains(en.nav.session)));
      expect(
        layoutErrors.map((e) => e.exceptionAsString()),
        everyElement(contains('overflowed')),
      );
    });

    // F.3 (fixed in apply-v2-visual-design 3.1): the Spanish metronome
    // header used to overflow by 1.8 px at 390 pt.
    testWidgets('the Spanish Dashboard lays out without overflow at 390 pt', (
      tester,
    ) async {
      await pumpInSpanish(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
