import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/dashboard/home_screen.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart' as app;
import '../../helpers/logs_widget_harness.dart';

void main() {
  testWidgets('a Logs card opens its details, Back returns to the same '
      'list, and reopening shows the saved mood', (tester) async {
    final facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(8, [savedLog(5, sessionId: 8)]),
      finishedDetails(7, [savedLog(1, mood: PieceMood.calm), savedLog(2)]),
    ]);
    final app = await pumpLogsApp(tester, facade);
    final card = find.byKey(const ValueKey('session-log-7'));
    final otherCard = find.byKey(const ValueKey('session-log-8'));

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(currentPath(app.router), '/logs/7');
    expect(find.byType(SessionLogDetailScreen), findsOneWidget);

    await tester.tap(pieceLogEdit(2));
    await tester.pumpAndSettle();
    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(currentPath(app.router), '/logs');
    expect(find.byType(LogsScreen), findsOneWidget);
    expect(find.byType(SessionLogDetailScreen), findsNothing);
    expect(card, findsOneWidget);
    expect(otherCard, findsOneWidget);

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(moodText(tester, 1), en.session.mood.calm);
    expect(moodText(tester, 2), en.session.mood.proud);
  });

  // Spec: V2 bottom bar tabs; Session tab starts a session.
  testWidgets('the bottom bar shows Home, Plan, Session and Progress with '
      'Home selected and no Logs tab; Start keeps the bar with Session '
      'highlighted and finishing returns to Home with it', (tester) async {
    final session = app.MockISessionFacade();
    final plan = app.MockIPlanFacade();
    final metrics = app.MockIMetricsFacade();
    app.stubSessionStorage(session);
    app.stubPlan(plan, []);
    app.stubMetrics(metrics);
    await app.pumpEnsayoApp(
      tester,
      session: session,
      plan: plan,
      metrics: metrics,
    );

    expect(find.byType(HomeScreen), findsOneWidget);
    final bar = tester.widget<NavigationBar>(app.navBar);
    expect(bar.selectedIndex, 0);
    expect(bar.destinations.map((d) => (d as NavigationDestination).label), [
      en.nav.home,
      en.nav.plan,
      en.nav.session,
      en.nav.progress,
    ]);
    expect(
      find.descendant(of: app.navBar, matching: find.text(en.logs.title)),
      findsNothing,
    );

    await app.startFromDashboard(tester);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(app.elapsedText, findsOneWidget);
    expect(app.navBar, findsOneWidget);
    expect(tester.widget<NavigationBar>(app.navBar).selectedIndex, 2);

    await app.tapVisible(tester, app.finishButton);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(app.navBar, findsOneWidget);
    expect(tester.widget<NavigationBar>(app.navBar).selectedIndex, 0);
  });
}
