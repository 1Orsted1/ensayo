import 'package:clock/clock.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/progress/progress_screen.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart' as app;
import '../../helpers/logs_widget_harness.dart';
import '../../helpers/progress_fixtures.dart';
import '../../helpers/progress_widget_harness.dart';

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
    expect(find.byKey(const ValueKey('progress-recap')), findsNothing);
    expect(find.byKey(const ValueKey('progress-week-bar-1')), findsNothing);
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
    await app.scrollToLogs(tester);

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
    // The detail edits must also refresh the recap, not just the detail.
    await scrollProgressTo(tester, find.byKey(const ValueKey('progress-flow')));
    expect(textInside('progress-flow', en.session.mood.proud), findsOneWidget);

    await app.scrollToLogs(tester);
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
    await app.scrollToLogs(tester);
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
    await app.scrollToLogs(tester);
    expect(
      find.descendant(
        of: find.byType(ProgressScreen),
        matching: find.byKey(const ValueKey('session-log-5')),
      ),
      findsOneWidget,
    );
    expect(_selectedTab(tester), 3);
  });

  testWidgets('latest recap shows time, streak, flow, ordered focus areas and '
      'a proportional week above Logs', (tester) async {
    final now = DateTime(2026, 12, 6, 18);
    final latest = finishedSummary(1, DateTime(2026, 12, 6, 16), minutes: 74);
    app.stubSessionStorage(
      session,
      finished: [
        latest,
        finishedSummary(2, DateTime(2026, 12, 5), minutes: 65),
      ],
    );
    when(session.getFinishedSessionDetails(1)).thenAnswer(
      (_) async => detailsFor(latest, [
        recapLog('Scales', minutes: 19, mood: PieceMood.inspired),
        recapLog('Chopin Nocturne', minutes: 35, mood: PieceMood.calm),
        recapLog('Hanon', minutes: 20, tempoBpm: 110, mood: PieceMood.inspired),
      ]),
    );
    await withClock(Clock.fixed(now), () => pumpApp(tester));
    await openProgress(tester);
    final material = MaterialLocalizations.of(
      tester.element(find.byType(ProgressScreen)),
    );
    expect(
      find.text(
        en.progress.recap.lastSession(
          date: material.formatMediumDate(latest.startedAt),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(en.progress.recap.wellDone), findsOneWidget);
    expect(textInside('progress-streak', '2 days'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('progress-total-minutes')))
          .textSpan!
          .toPlainText(),
      '74 min',
    );
    expect(
      textInside(
        'progress-above-average',
        en.progress.recap.aboveAverage(percent: 14),
      ),
      findsOneWidget,
    );
    expect(find.text(en.progress.recap.target(minutes: 60)), findsOneWidget);
    expect(
      textInside('progress-flow', en.session.mood.inspired),
      findsOneWidget,
    );
    await scrollProgressTo(
      tester,
      find.byKey(const ValueKey('progress-focus-area-2')),
    );
    expect(
      textInside('progress-focus-area-0', 'Chopin Nocturne'),
      findsOneWidget,
    );
    expect(textInside('progress-focus-area-0', '35 min'), findsOneWidget);
    expect(textInside('progress-focus-area-1', 'Hanon'), findsOneWidget);
    expect(textInside('progress-focus-area-1', '110 BPM'), findsOneWidget);
    expect(textInside('progress-focus-area-2', 'Scales'), findsOneWidget);
    await scrollProgressTo(
      tester,
      find.byKey(const ValueKey('progress-week-bar-7')),
    );
    for (var day = 1; day <= 7; day++) {
      final bar = find.byKey(ValueKey('progress-week-bar-$day'));
      expect(bar, findsOneWidget);
      final minutes = day == 7
          ? 74
          : day == 6
          ? 65
          : 0;
      final fill = tester.widget<FractionallySizedBox>(
        find.descendant(of: bar, matching: find.byType(FractionallySizedBox)),
      );
      expect(fill.heightFactor, closeTo(minutes / 74, 0.0001));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: bar,
                          matching: find.byType(DecoratedBox),
                        )
                        .last,
                  )
                  .decoration
              as BoxDecoration;
      final colors = Theme.of(tester.element(bar)).colorScheme;
      expect(
        decoration.color,
        day == 7 ? colors.tertiaryFixedDim : colors.primaryContainer,
      );
    }
    await app.scrollToLogs(tester);
    expect(find.byKey(const ValueKey('session-log-1')), findsOneWidget);
    expect(find.text(en.progress.recap.wellDone).hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('finishing returns Home without a summary, then Progress '
      'shows the new recap and saved log', (tester) async {
    final store = app.stubSessionStorage(session);
    when(session.getFinishedSessionDetails(any)).thenAnswer((call) async {
      final id = call.positionalArguments.single as int;
      final matches = store.finished.where((s) => s.id == id);
      return matches.isEmpty ? null : detailsFor(matches.single, store.logs);
    });
    await pumpApp(tester);
    await app.startFromDashboard(tester);
    await tester.pump(const Duration(minutes: 5));
    await app.tapVisible(tester, app.finishButton);
    expect(appRouter.state.uri.path, '/home');
    expect(_selectedTab(tester), 0);
    expect(find.byKey(const ValueKey('progress-recap')), findsNothing);
    await openProgress(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('progress-total-minutes')))
          .textSpan!
          .toPlainText(),
      '5 min',
    );
    await app.scrollToLogs(tester);
    expect(find.byKey(const ValueKey('session-log-1')), findsOneWidget);
  });
}
