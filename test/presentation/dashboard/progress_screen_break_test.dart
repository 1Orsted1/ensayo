import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/dashboard/progress_screen.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart' as app;
import '../../helpers/logs_widget_harness.dart';

final _progressTab = find.descendant(
  of: app.navBar,
  matching: find.text(en.nav.progress),
);
final _card5 = find.byKey(const ValueKey('session-log-5'));

int _selectedTab(WidgetTester tester) =>
    tester.widget<NavigationBar>(app.navBar).selectedIndex;

void main() {
  late MockISessionFacade session;
  late app.MockIPlanFacade plan;
  late app.MockIMetricsFacade metrics;

  setUp(() {
    session = MockISessionFacade();
    plan = app.MockIPlanFacade();
    metrics = app.MockIMetricsFacade();
    app.stubSessionStorage(session);
    stubSessionStorage(session, [
      finishedDetails(5, [savedLog(1, sessionId: 5)]),
    ]);
    app.stubPlan(plan, []);
    app.stubMetrics(metrics);
  });

  Future<void> pumpApp(WidgetTester tester) =>
      app.pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

  void expectProgressList(WidgetTester tester) {
    expect(appRouter.state.uri.path, '/progress');
    expect(_selectedTab(tester), 3);
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(find.byType(SessionLogDetailScreen), findsNothing);
    expect(_card5, findsOneWidget);
  }

  // Spec: Invalid or unavailable detail.
  for (final malformed in ['abc', '0', '-1', '+5', '5.0', '5abc', '%20']) {
    testWidgets('/logs/$malformed lands on Progress with no detail or '
        'editor', (tester) async {
      await pumpApp(tester);

      appRouter.go('/logs/$malformed');
      await tester.pumpAndSettle();

      expectProgressList(tester);
      expect(find.byType(PieceMoodForm), findsNothing);
      expect(anyEditButton, findsNothing);
      verifyNever(session.getFinishedSessionDetails(any));
    });
  }

  testWidgets('a link to a missing, discarded or unfinished session shows '
      'unavailable with no editor, and its Back lands on Progress', (
    tester,
  ) async {
    // The facade reports null for every one of those ids.
    await pumpApp(tester);

    appRouter.go('/logs/99');
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('session-detail-unavailable')),
      findsOneWidget,
    );
    expect(anyEditButton, findsNothing);
    expect(_selectedTab(tester), 3);
    verify(session.getFinishedSessionDetails(99)).called(1);

    await tester.tap(find.byKey(const ValueKey('session-detail-back')));
    await tester.pumpAndSettle();
    expectProgressList(tester);
  });

  testWidgets('an open detail stays open after switching to Home and back '
      'to Progress', (tester) async {
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    await tester.tap(_card5);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: app.navBar, matching: find.text(en.nav.home)),
    );
    await tester.pumpAndSettle();
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();

    expect(find.byType(SessionLogDetailScreen), findsOneWidget);
    expect(pieceLog(1), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expectProgressList(tester);
  });

  testWidgets('a double tap on a Progress log card opens one detail, and '
      'one Back returns to the list', (tester) async {
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();

    await tester.tap(_card5);
    await tester.tap(_card5, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expectProgressList(tester);
  }); // 2.F1 (fixed): each tap used to push its own /logs/5 detail.

  // Baseline Logs failure behavior, now inside Progress.
  testWidgets('a Logs load failure in Progress offers Retry, which loads '
      'the list', (tester) async {
    when(session.getFinishedSessions()).thenThrow(Exception('disk I/O'));
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();

    expect(find.text(en.logs.loadFailure), findsOneWidget);
    expect(_card5, findsNothing);
    expect(app.navBar, findsOneWidget);

    stubSessionStorage(session, [
      finishedDetails(5, [savedLog(1, sessionId: 5)]),
    ]);
    await tester.tap(find.text(en.logs.retry));
    await tester.pumpAndSettle();

    expectProgressList(tester);
    expect(find.byType(LogsScreen), findsOneWidget);
  });

  // Spec: Offline logs — on-device saves persist across restart.
  testWidgets('a mood saved from Progress is still there after a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    await tester.tap(_card5);
    await tester.pumpAndSettle();
    await tester.tap(pieceLogEdit(1));
    await tester.pumpAndSettle();
    await tester.tap(moodChip('inspired'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    await pumpApp(tester);
    appRouter.go('/logs/5');
    await tester.pumpAndSettle();

    expect(moodText(tester, 1), en.session.mood.inspired);
    expect(_selectedTab(tester), 3);
  });
}
