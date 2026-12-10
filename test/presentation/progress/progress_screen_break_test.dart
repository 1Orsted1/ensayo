import 'package:ensayo/application/theme/theme_cubit.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/injection.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/progress/progress_screen.dart';
import 'package:ensayo/presentation/progress/widgets/total_time_card.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart' as app;
import '../../helpers/logs_widget_harness.dart';
import '../../helpers/progress_widget_harness.dart';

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

  Future<void> expectProgressList(WidgetTester tester) async {
    await app.scrollToLogs(tester);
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
      // The recap reads the latest session's details on startup; only reads
      // caused by the link below count.
      clearInteractions(session);

      appRouter.go('/logs/$malformed');
      await tester.pumpAndSettle();

      await expectProgressList(tester);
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
    await expectProgressList(tester);
  });

  testWidgets('an open detail stays open after switching to Home and back '
      'to Progress', (tester) async {
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    await app.scrollToLogs(tester);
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
    await expectProgressList(tester);
  });

  testWidgets('a double tap on a Progress log card opens one detail, and '
      'one Back returns to the list', (tester) async {
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    await app.scrollToLogs(tester);

    await tester.tap(_card5);
    await tester.tap(_card5, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await expectProgressList(tester);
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
    // The recap shows its own retry when sessions can't be read.
    await tester.tap(
      find.descendant(
        of: find.byType(LogsScreen),
        matching: find.text(en.logs.retry),
      ),
    );
    await tester.pumpAndSettle();

    await expectProgressList(tester);
    expect(find.byType(LogsScreen), findsOneWidget);
  });

  // Spec: Offline logs — on-device saves persist across restart.
  testWidgets('a mood saved from Progress is still there after a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    await app.scrollToLogs(tester);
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

  testWidgets('recap retry recovers independently while Logs remains usable', (
    tester,
  ) async {
    when(
      session.getFinishedSessionDetails(5),
    ).thenAnswer((_) async => throw StateError('disk I/O'));
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    final failure = find.byKey(const ValueKey('progress-recap-failure'));
    expect(find.text(en.progress.recap.loadFailure), findsOneWidget);
    expect(find.byKey(const ValueKey('progress-total-minutes')), findsNothing);
    expect(_card5, findsOneWidget);
    clearInteractions(session);
    stubSessionStorage(session, [
      finishedDetails(5, [savedLog(1, sessionId: 5)]),
    ]);
    await tester.tap(
      find.descendant(of: failure, matching: find.text(en.logs.retry)),
    );
    await tester.pumpAndSettle();
    expect(failure, findsNothing);
    expect(
      find.byKey(const ValueKey('progress-total-minutes')),
      findsOneWidget,
    );
    verify(session.getFinishedSessionDetails(5)).called(1);
    verify(session.getFinishedSessions()).called(1);
  });

  testWidgets(
    'free practice hides flow and comparison and uses full time row',
    (tester) async {
      stubSessionStorage(session, [finishedDetails(5, [])]);
      await pumpApp(tester);
      await tester.tap(_progressTab);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('progress-flow')), findsNothing);
      expect(
        find.byKey(const ValueKey('progress-above-average')),
        findsNothing,
      );
      final total = find.byType(TotalTimeCard);
      expect(tester.getSize(total).width, greaterThan(300));
      expect(find.text(en.logs.detailEmpty), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a 160-character title keeps minutes visible at mobile width', (
    tester,
  ) async {
    stubSessionStorage(session, [
      finishedDetails(5, [
        savedLog(
          1,
          sessionId: 5,
        ).copyWith(pieceTitle: List.filled(160, 'W').join()),
      ]),
    ]);
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('progress-focus-area-0'));
    await scrollProgressTo(tester, row);
    final minutes = textInside('progress-focus-area-0', '10 min');
    expect(minutes.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(minutes).right,
      lessThanOrEqualTo(tester.getRect(row).right),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Spanish recap localizes labels, date, mood and chart semantics '
      'in dark theme', (tester) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
    addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
    final es = AppLocale.es.buildSync();
    stubSessionStorage(session, [
      finishedDetails(5, [savedLog(1, sessionId: 5, mood: PieceMood.calm)]),
    ]);
    await pumpApp(tester);
    getIt<ThemeCubit>().setTheme(SelectedTheme.dark);
    await tester.pumpAndSettle();
    appRouter.go('/progress');
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(ProgressScreen))).brightness,
      Brightness.dark,
    );
    expect(find.text(es.progress.recap.wellDone), findsOneWidget);
    expect(find.text(es.progress.recap.currentStreak), findsOneWidget);
    expect(find.text(es.progress.recap.totalTime), findsOneWidget);
    expect(find.text(es.progress.recap.sessionFlow), findsOneWidget);
    expect(textInside('progress-flow', es.session.mood.calm), findsOneWidget);
    final date = finishedDetails(5, []).session.startedAt;
    final material = MaterialLocalizations.of(
      tester.element(find.byType(ProgressScreen)),
    );
    expect(
      find.text(
        es.progress.recap.lastSession(date: material.formatMediumDate(date)),
      ),
      findsOneWidget,
    );
    expect(material.formatMediumDate(date), contains('nov'));
    await scrollProgressTo(
      tester,
      find.byKey(const ValueKey('progress-week-bar-1')),
    );
    expect(find.text(es.progress.recap.weeklyActivity), findsOneWidget);
    expect(find.text(es.progress.recap.thisWeek), findsOneWidget);
    final semantics = tester.ensureSemantics();
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('progress-week-bar-1')))
          .label,
      contains('lunes'),
    );
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  // Spec: Weekly activity chart — Screen reader. Regression for 5.1.
  testWidgets('each weekly day has its own screen-reader focus node', (
    tester,
  ) async {
    await pumpApp(tester);
    appRouter.go('/progress');
    await tester.pumpAndSettle();
    await scrollProgressTo(
      tester,
      find.byKey(const ValueKey('progress-week-bar-4')),
    );
    final semantics = tester.ensureSemantics();
    try {
      final nodeIds = <int>{};
      for (var day = 1; day <= 7; day++) {
        nodeIds.add(
          tester
              .getSemantics(find.byKey(ValueKey('progress-week-bar-$day')))
              .id,
        );
      }
      expect(
        nodeIds,
        hasLength(7),
        reason:
            'Each day must be focusable independently, not merged '
            'with the chart heading and all other days.',
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('older log opens after recap scrolls away; Back refreshes once '
      'and preserves scroll position', (tester) async {
    stubSessionStorage(session, [
      for (var id = 20; id >= 1; id--)
        finishedDetails(id, [savedLog(id, sessionId: id)]),
    ]);
    await pumpApp(tester);
    await tester.tap(_progressTab);
    await tester.pumpAndSettle();
    final older = find.byKey(const ValueKey('session-log-1'));
    await scrollProgressTo(tester, older);
    expect(find.text(en.progress.recap.wellDone).hitTestable(), findsNothing);
    final offset = progressPosition(tester).pixels;
    await tester.tap(older);
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/logs/1');
    clearInteractions(session);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/progress');
    expect(progressPosition(tester).pixels, closeTo(offset, 1));
    expect(older.hitTestable(), findsOneWidget);
    verify(session.getFinishedSessions()).called(1);
    verify(session.getFinishedSessionDetails(20)).called(1);
  });
}
