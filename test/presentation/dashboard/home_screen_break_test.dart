import 'dart:async';

import 'package:clock/clock.dart';
import 'package:ensayo/application/theme/theme_cubit.dart';
import 'package:ensayo/domain/metrics/metrics_data.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/injection.dart';
import 'package:ensayo/presentation/daily_goal/daily_goal_form.dart';
import 'package:ensayo/presentation/dashboard/home_screen.dart';
import 'package:ensayo/presentation/dashboard/widgets/daily_goal_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/metronome_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/practice_streak_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/quick_start_card.dart';
import 'package:ensayo/presentation/dashboard/widgets/recent_pieces_card.dart';
import 'package:ensayo/presentation/session/active_session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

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
final _metronome = find.byType(MetronomeCard);

Finder _in(Finder parent, String text) =>
    find.descendant(of: parent, matching: find.text(text));

/// How Home is shown: locale, appearance, logical width and text scale.
typedef _Look = ({bool spanish, bool dark, double width, double scale});

String _describe(_Look look) =>
    '${look.spanish ? 'es' : 'en'}, ${look.dark ? 'dark' : 'light'}, '
    '${look.width.toInt()} pt, text x${look.scale}';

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
    stubPlan(plan, []);
    stubMetrics(metrics);
  });

  Future<EnsayoApp> pumpHome(WidgetTester tester) =>
      pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);

  /// Mounts Home in [look], scrolls to the bottom so every lazy card is
  /// built, and returns the layout errors reported along the way.
  Future<List<FlutterErrorDetails>> pumpHomeIn(
    WidgetTester tester,
    _Look look,
  ) async {
    if (look.spanish) {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
    }
    tester.platformDispatcher.textScaleFactorTestValue = look.scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    try {
      await pumpHome(tester);
      tester.view.physicalSize = Size(look.width * 3, 2532);
      if (look.dark) getIt<ThemeCubit>().setTheme(SelectedTheme.dark);
      await tester.pumpAndSettle();
      await scrollTo(tester, _metronome);
      await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
      await tester.pumpAndSettle();
      final exception = tester.takeException();
      if (exception != null) {
        errors.add(FlutterErrorDetails(exception: exception));
      }
    } finally {
      FlutterError.onError = previousOnError;
    }
    return errors;
  }

  testWidgets('with real streak and goal data, Home still shows no recent '
      'pieces, View all, mastery percentages, tip or recording card, '
      'profile action or metronome Start', (tester) async {
    stubSessionStorage(
      session,
      finished: [_finishedDaysAgo(0), _finishedDaysAgo(1)],
    );
    await pumpHome(tester);
    await scrollTo(tester, _metronome);
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(find.byType(RecentPiecesCard), findsNothing);
    expect(find.text(en.home.recentPieces.title), findsNothing);
    expect(find.text(en.home.recentPieces.viewAll), findsNothing);
    for (final category in ['Learning', 'Polishing', 'Not mastered']) {
      expect(find.text(category), findsNothing);
    }
    expect(
      find.textContaining(RegExp('mastered', caseSensitive: false)),
      findsNothing,
    );
    expect(
      find.textContaining(RegExp('tip', caseSensitive: false)),
      findsNothing,
    );
    for (final icon in [
      Icons.mic,
      Icons.mic_none,
      Icons.fiber_manual_record,
      Icons.lightbulb_outline,
      Icons.lightbulb,
      Icons.person,
      Icons.account_circle,
    ]) {
      expect(find.byIcon(icon), findsNothing, reason: '$icon');
    }
    expect(find.byType(CircleAvatar), findsNothing);

    // The only app bar action is the appearance toggle.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(IconButton),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.nightlight_outlined), findsOneWidget);

    // The metronome stays a static preview: nothing in it starts or plays.
    for (final control in [
      find.byType(ButtonStyleButton),
      find.byType(IconButton),
      find.byType(FloatingActionButton),
      find.byIcon(Icons.play_arrow_rounded),
      find.byIcon(Icons.play_arrow),
      find.text(en.quickStartCard.startSession),
    ]) {
      expect(find.descendant(of: _metronome, matching: control), findsNothing);
    }
    // The single Start lives in the hero.
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: _hero,
        matching: find.byIcon(Icons.play_arrow_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('while metrics reload, the streak shows a spinner instead of '
      'a number and the goal tile cannot open the editor', (tester) async {
    final app = await pumpHome(tester);
    final pending = Completer<MetricsData>();
    when(metrics.getMetrics()).thenAnswer((_) => pending.future);

    unawaited(app.metrics.load());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.descendant(
        of: _streak,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(_in(_streak, '0 days'), findsNothing);
    final ring = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: _goal,
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(ring.value, isNull);

    await tester.tap(_goal);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(DailyGoalForm), findsNothing);

    pending.complete(const MetricsData(id: 1, dailyGoalInMinutes: 60));
    await tester.pumpAndSettle();
    expect(_in(_streak, '0 days'), findsOneWidget);
    await tester.tap(_goal);
    await tester.pumpAndSettle();
    expect(find.byType(DailyGoalForm), findsOneWidget);
  });

  testWidgets('a failed metrics read shows "couldn\'t load" in the streak '
      'tile, keeps the goal editor closed, and lays out in Spanish at '
      '320 pt with large text', (tester) async {
    when(metrics.getMetrics()).thenThrow(Exception('disk I/O error'));
    final errors = await pumpHomeIn(tester, (
      spanish: true,
      dark: false,
      width: 320,
      scale: 1.3,
    ));
    final es = AppLocale.es.buildSync();

    await scrollTo(tester, _streak);
    expect(_in(_streak, es.practiceStreak.loadFailure), findsOneWidget);
    expect(_in(_streak, '0 días'), findsNothing);
    await tester.tap(_goal);
    await tester.pumpAndSettle();
    expect(find.byType(DailyGoalForm), findsNothing);
    expect(errors.map((e) => e.exceptionAsString()), isEmpty);
  });

  for (final dark in [false, true]) {
    testWidgets('a failed metrics read shows "couldn\'t load" in the goal '
        'tile, with no minutes or percent and no editor, in Spanish '
        '${dark ? 'dark' : 'light'} at 320 pt with large text', (tester) async {
      when(metrics.getMetrics()).thenThrow(Exception('disk I/O error'));
      final errors = await pumpHomeIn(tester, (
        spanish: true,
        dark: dark,
        width: 320,
        scale: 1.3,
      ));
      final es = AppLocale.es.buildSync();

      await scrollTo(tester, _goal);
      expect(_in(_goal, es.dailyGoal.loadFailure), findsOneWidget);
      expect(_in(_goal, en.dailyGoal.loadFailure), findsNothing);
      expect(
        find.descendant(
          of: _goal,
          matching: find.textContaining(RegExp(r'\d')),
        ),
        findsNothing,
      );
      expect(
        Theme.of(tester.element(_goal)).brightness,
        dark ? Brightness.dark : Brightness.light,
      );
      expect(errors.map((e) => e.exceptionAsString()), isEmpty);

      // Tapping twice, in case the first tap only took focus.
      await tester.tap(_goal);
      await tester.pumpAndSettle();
      await tester.tap(_goal);
      await tester.pumpAndSettle();
      expect(find.byType(DailyGoalForm), findsNothing);
    });
  }

  testWidgets('after a failed metrics read, a reload that succeeds brings '
      'back the real minutes, percent and goal editor', (tester) async {
    when(metrics.getMetrics()).thenThrow(Exception('disk I/O error'));
    stubSessionStorage(
      session,
      finished: [_finishedDaysAgo(0, loggedMinutes: 45)],
    );
    final app = await pumpHome(tester);
    expect(_in(_goal, en.dailyGoal.loadFailure), findsOneWidget);

    stubMetrics(metrics, goal: 90);
    await app.metrics.load();
    await tester.pumpAndSettle();

    expect(_in(_goal, en.dailyGoal.loadFailure), findsNothing);
    expect(_in(_goal, '45'), findsOneWidget);
    expect(_in(_goal, '/ 90 min'), findsOneWidget);
    expect(_in(_goal, en.dailyGoal.progress(percent: 50)), findsOneWidget);
    await tester.tap(_goal);
    await tester.pumpAndSettle();
    expect(find.byType(DailyGoalForm), findsOneWidget);
  });

  for (final look in <_Look>[
    (spanish: true, dark: false, width: 390, scale: 1.0),
    (spanish: true, dark: true, width: 390, scale: 1.0),
    (spanish: false, dark: false, width: 320, scale: 1.0),
    (spanish: false, dark: true, width: 320, scale: 1.3),
    (spanish: true, dark: false, width: 320, scale: 1.3),
    (spanish: true, dark: true, width: 320, scale: 1.3),
  ]) {
    testWidgets('Home lays out without overflow (${_describe(look)})', (
      tester,
    ) async {
      final errors = await pumpHomeIn(tester, look);
      expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      expect(
        Theme.of(tester.element(find.byType(HomeScreen))).brightness,
        look.dark ? Brightness.dark : Brightness.light,
      );
      if (look.spanish) {
        final es = AppLocale.es.buildSync();
        await scrollTo(tester, _hero);
        expect(_in(_hero, es.home.quickStart.eyebrow), findsOneWidget);
        expect(_in(_hero, es.quickStartCard.startSession), findsOneWidget);
        expect(_in(_streak, es.practiceStreak.title), findsOneWidget);
        expect(find.text(en.home.quickStart.eyebrow), findsNothing);
        expect(find.text(en.practiceStreak.title), findsNothing);
      }
    });
  }

  testWidgets('a 365-day streak and a 240-minute goal fit the stats tiles '
      'in Spanish at 320 pt with large text, and Start is still reachable', (
    tester,
  ) async {
    stubMetrics(metrics, goal: 240);
    stubSessionStorage(
      session,
      finished: [for (var day = 1; day <= 365; day++) _finishedDaysAgo(day)],
    );
    final errors = await pumpHomeIn(tester, (
      spanish: true,
      dark: true,
      width: 320,
      scale: 1.3,
    ));
    final es = AppLocale.es.buildSync();

    await scrollTo(tester, _streak);
    expect(_in(_streak, '365 días'), findsOneWidget);
    expect(_in(_goal, '0'), findsOneWidget);
    expect(_in(_goal, '/ 240 min'), findsOneWidget);
    expect(errors.map((e) => e.exceptionAsString()), isEmpty);

    await tapVisible(
      tester,
      find.descendant(
        of: _hero,
        matching: find.text(es.quickStartCard.startSession),
      ),
    );
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
  });

  testWidgets('240 minutes against a 60-minute goal reads 240 / 60 with a '
      'full ring and 100 %, never 400 %', (tester) async {
    stubSessionStorage(
      session,
      finished: [_finishedDaysAgo(0, loggedMinutes: 240)],
    );
    // The tile's overflow at this size is judged by the 3.F1 tests below.
    await pumpHomeIn(tester, (
      spanish: false,
      dark: false,
      width: 390,
      scale: 1.0,
    ));

    await scrollTo(tester, _goal);
    expect(_in(_goal, '240'), findsOneWidget);
    expect(_in(_goal, '/ 60 min'), findsOneWidget);
    expect(_in(_goal, en.dailyGoal.progress(percent: 100)), findsOneWidget);
    expect(find.textContaining('400'), findsNothing);
    final ring = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: _goal,
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(ring.value, 1.0);
  });

  // 3.F1 (fixed): three-digit minutes used to overflow the goal tile.
  testWidgets('three-digit minutes today fit the goal tile at 390 pt', (
    tester,
  ) async {
    stubMetrics(metrics, goal: 240);
    stubSessionStorage(
      session,
      finished: [_finishedDaysAgo(0, loggedMinutes: 240)],
    );
    final errors = await pumpHomeIn(tester, (
      spanish: false,
      dark: false,
      width: 390,
      scale: 1.0,
    ));
    expect(errors.map((e) => e.exceptionAsString()), isEmpty);
  });

  // 3.F1 (fixed): two digits used to overflow at 320 pt with text x1.3.
  testWidgets(
    'two-digit minutes today fit the goal tile at 320 pt with large text',
    (tester) async {
      stubSessionStorage(
        session,
        finished: [_finishedDaysAgo(0, loggedMinutes: 45)],
      );
      final errors = await pumpHomeIn(tester, (
        spanish: true,
        dark: false,
        width: 320,
        scale: 1.3,
      ));
      expect(errors.map((e) => e.exceptionAsString()), isEmpty);
    },
  );

  testWidgets('with a session in progress the hero reads Resume, in Spanish '
      'at 320 pt with large text, and opens that same session', (tester) async {
    store.unfinished = PracticeSession(
      id: 9,
      startedAt: clock.now().subtract(const Duration(minutes: 3)),
    );
    final errors = await pumpHomeIn(tester, (
      spanish: true,
      dark: false,
      width: 320,
      scale: 1.3,
    ));
    final es = AppLocale.es.buildSync();
    final resume = find.descendant(
      of: _hero,
      matching: find.text(es.quickStartCard.resumeSession),
    );

    await scrollTo(tester, _hero);
    expect(resume, findsOneWidget);
    expect(find.text(es.quickStartCard.startSession), findsNothing);
    expect(errors.map((e) => e.exceptionAsString()), isEmpty);

    await tapVisible(tester, resume);
    verifyNever(session.startSession(any));
    expect(find.byType(ActiveSessionScreen), findsOneWidget);
    expect(textOf(tester, elapsedText), startsWith('00:03:'));
  });
}
