import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/presentation/dashboard/progress_screen.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/practice_streak_card.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:ensayo/presentation/session/piece_log_form.dart';
import 'package:ensayo/presentation/session/widgets/session_goal_row.dart';
import 'package:ensayo/presentation/session/widgets/session_timer_card.dart';
import 'package:ensayo/presentation/session/widgets/streak_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

const _nocturne = Piece(id: 1, title: 'Nocturne', targetBpm: 72);
const _etude = Piece(id: 2, title: 'Etude');

void main() {
  late MockISessionFacade session;
  late MockIPlanFacade plan;
  late MockIMetricsFacade metrics;

  setUp(() {
    session = MockISessionFacade();
    plan = MockIPlanFacade();
    metrics = MockIMetricsFacade();
    stubSessionStorage(session);
    stubPlan(plan, [_nocturne, _etude]);
    stubMetrics(metrics);
  });

  testWidgets('start from the Dashboard, log two pieces and finish: the '
      'Dashboard, streak, daily goal and Logs all show the new session', (
    tester,
  ) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    // The session runs inside the Session tab, with the bar still shown.
    expect(navBar, findsOneWidget);
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 2);

    await tester.pump(const Duration(minutes: 15));
    await tapVisible(tester, logButton);
    await tester.pump(const Duration(minutes: 10));
    await tapVisible(tester, logButton);
    expect(find.text(en.session.queueDone), findsOneWidget);
    await tapVisible(tester, finishButton);

    verify(session.finishSession(1, any)).called(1);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(navBar, findsOneWidget);
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 0);
    expect(startButton, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PracticeStreak),
        matching: find.text('1 day'),
      ),
      findsOneWidget,
    );
    final goalCard = find.byType(DailyGoalCard);
    expect(
      find.descendant(of: goalCard, matching: find.text('25')),
      findsOneWidget,
    );

    // Logs now live inside Progress.
    await tester.tap(find.text(en.nav.progress));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ProgressScreen),
        matching: find.byType(LogsScreen),
      ),
      findsOneWidget,
    );
    final card = find.byKey(const ValueKey('session-log-1'));
    expect(
      find.descendant(of: card, matching: find.text('25')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('2 pieces')),
      findsOneWidget,
    );
  });

  testWidgets('the timer counts up from the start time as HH:MM:SS', (
    tester,
  ) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);
    expect(textOf(tester, elapsedText), '00:00:00');

    await tester.pump(const Duration(hours: 1, minutes: 2, seconds: 5));

    expect(textOf(tester, elapsedText), '01:02:05');
  });

  // Spec: Active Session visual hierarchy.
  testWidgets('the mint hero holds the timer, pieces line, streak and '
      'Finish, above the goal row and the Active logger', (tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);
    final hero = find.byType(SessionTimerCard);
    Finder inHero(Finder finder) => find.descendant(of: hero, matching: finder);

    expect(inHero(elapsedText), findsOneWidget);
    expect(inHero(find.text('0 pieces completed')), findsOneWidget);
    expect(inHero(find.byType(StreakChip)), findsOneWidget);
    expect(inHero(find.text('0 days')), findsOneWidget);
    expect(inHero(finishButton), findsOneWidget);
    // Reachable on arrival, without scrolling.
    expect(finishButton.hitTestable(), findsOneWidget);

    final context = tester.element(hero);
    final fill = tester.widget<ColoredBox>(
      find.descendant(of: hero, matching: find.byType(ColoredBox)).first,
    );
    expect(fill.color, Theme.of(context).colorScheme.primaryContainer);

    final finishBottom = tester.getBottomLeft(finishButton).dy;
    final goalTop = tester.getTopLeft(find.byType(SessionGoalRow)).dy;
    final loggerHeading = tester.getTopLeft(find.text(en.session.activeLogger));
    final loggerTop = tester.getTopLeft(find.byType(PieceLogForm)).dy;
    expect(finishBottom, lessThan(goalTop));
    expect(goalTop, lessThan(loggerHeading.dy));
    expect(loggerHeading.dy, lessThan(loggerTop));
    expect(find.text('PIECE 1 OF 2'), findsOneWidget);
  });

  // Spec: Session tab resumes active practice (Resume from Home; the
  // Session-tab path is covered in the navigation suites).
  testWidgets('ten minutes into a session, a restart and Resume from Home '
      'reopen the same session at its original start time', (tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 10));

    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    expect(find.byType(ActiveSessionScreen), findsNothing);
    expect(resumeButton, findsOneWidget);
    await tester.tap(resumeButton);
    await tester.pumpAndSettle();

    verify(session.startSession(any)).called(1);
    expect(textOf(tester, elapsedText), startsWith('00:10:0'));
    expect(
      find.descendant(
        of: find.byType(SessionTimerCard),
        matching: finishButton,
      ),
      findsOneWidget,
    );
  });
}
