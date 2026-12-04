import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/dashboard/progress_screen.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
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
    app.stubPlan(plan, []);
    app.stubMetrics(metrics);
  });

  Future<void> pumpApp(WidgetTester tester) =>
      app.pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

  Future<void> openProgress(WidgetTester tester) async {
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
  }

  // Spec: Logs are Progress subcontent — First run.
  testWidgets('on first run Progress shows its Logs section with the calm '
      'empty state', (tester) async {
    await pumpApp(tester);
    await openProgress(tester);

    expect(_selectedTab(tester), 3);
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ProgressScreen),
        matching: find.text(en.logs.title),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(LogsScreen),
        matching: find.text(en.logs.empty),
      ),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  // Spec: Open and edit a finished log; Existing detail link (Back).
  testWidgets('a session opened from Progress can change and clear a mood, '
      'and Back returns to Progress with only the mood changed', (
    tester,
  ) async {
    stubSessionStorage(session, [
      finishedDetails(7, [
        savedLog(1, sessionId: 7, mood: PieceMood.calm, note: 'Even'),
        savedLog(2, sessionId: 7, minutes: 15, tempoBpm: 80),
      ]),
    ]);
    await pumpApp(tester);
    await openProgress(tester);

    await tester.tap(find.byKey(const ValueKey('session-log-7')));
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/logs/7');
    expect(find.byType(SessionLogDetailScreen), findsOneWidget);
    expect(app.navBar, findsOneWidget);
    expect(_selectedTab(tester), 3);

    await tester.tap(pieceLogEdit(2));
    await tester.pumpAndSettle();
    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();
    await tester.tap(pieceLogEdit(1));
    await tester.pumpAndSettle();
    await tester.tap(moodRemove);
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    verify(session.updatePieceMood(logId: 2, mood: PieceMood.proud)).called(1);
    verify(session.updatePieceMood(logId: 1, mood: null)).called(1);
    expect(moodText(tester, 2), en.session.mood.proud);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/progress');
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(find.byType(SessionLogDetailScreen), findsNothing);
    expect(_selectedTab(tester), 3);

    await tester.tap(find.byKey(const ValueKey('session-log-7')));
    await tester.pumpAndSettle();
    expect(moodText(tester, 2), en.session.mood.proud);
    expect(moodText(tester, 1), isNot(en.session.mood.calm));
    expect(
      find.descendant(of: pieceLog(1), matching: find.text('Even')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: pieceLog(2), matching: find.textContaining('15')),
      findsWidgets,
    );
    expect(
      find.descendant(of: pieceLog(2), matching: find.textContaining('80')),
      findsWidgets,
    );
  });

  // Spec: Logs navigation remains compatible.
  testWidgets('/logs opens Progress with its Logs', (tester) async {
    stubSessionStorage(session, [
      finishedDetails(5, [savedLog(1)]),
    ]);
    await pumpApp(tester);

    appRouter.go('/logs');
    await tester.pumpAndSettle();

    expect(appRouter.state.uri.path, '/progress');
    expect(_selectedTab(tester), 3);
    expect(find.byType(LogsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('session-log-5')), findsOneWidget);
  });

  testWidgets('a valid /logs/:id link opens the detail inside Progress and '
      'Back lands on the Logs list', (tester) async {
    stubSessionStorage(session, [
      finishedDetails(5, [savedLog(1, sessionId: 5)]),
    ]);
    await pumpApp(tester);

    appRouter.go('/logs/5');
    await tester.pumpAndSettle();

    expect(find.byType(SessionLogDetailScreen), findsOneWidget);
    expect(pieceLog(1), findsOneWidget);
    expect(app.navBar, findsOneWidget);
    expect(_selectedTab(tester), 3);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SessionLogDetailScreen), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ProgressScreen),
        matching: find.byKey(const ValueKey('session-log-5')),
      ),
      findsOneWidget,
    );
    expect(_selectedTab(tester), 3);
  });
}
