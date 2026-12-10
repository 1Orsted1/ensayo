import 'package:clock/clock.dart';
import 'package:ensayo/app.dart';
import 'package:ensayo/application/progress/progress_bloc.dart';
import 'package:ensayo/presentation/progress/progress_screen.dart';
import 'package:ensayo/application/logs/logs_bloc.dart';
import 'package:ensayo/application/logs/session_log_detail_bloc.dart';
import 'package:ensayo/application/metrics/metrics_cubit.dart';
import 'package:ensayo/application/plan/plan_bloc.dart';
import 'package:ensayo/application/session/session_bloc.dart';
import 'package:ensayo/application/theme/theme_cubit.dart';
import 'package:ensayo/domain/metrics/metrics_data.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/domain/theme/i_personalized_theme.dart';
import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/injection.dart';
import 'package:ensayo/presentation/core/app_router.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_dark.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_light.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mockito/mockito.dart';

import 'app_mocks.dart';
import 'plan_mocks.dart';
import 'session_mocks.dart';

export 'app_mocks.dart';
export 'plan_mocks.dart';
export 'session_mocks.dart';

final en = AppLocale.en.buildSync();

final startButton = find.text(en.quickStartCard.startSession);
final resumeButton = find.text(en.quickStartCard.resumeSession);
final navBar = find.byType(NavigationBar);
final elapsedText = find.byKey(const ValueKey('session-elapsed-time'));
final finishButton = find.byKey(const ValueKey('finish-session-button'));
final closeButton = find.byKey(const ValueKey('close-session-button'));
final logButton = find.byKey(const ValueKey('log-piece-button'));
final skipButton = find.byKey(const ValueKey('skip-piece-button'));
final noteField = find.byKey(const ValueKey('piece-note-input'));
final tempoField = find.byKey(const ValueKey('piece-tempo-input'));
final tempoIncrease = find.byKey(const ValueKey('tempo-increase'));
final tempoDecrease = find.byKey(const ValueKey('tempo-decrease'));
final durationValue = find.byKey(const ValueKey('duration-value'));
final durationSlider = find.byKey(const ValueKey('duration-slider'));
final goalIncrease = find.byKey(const ValueKey('daily-goal-increase'));
final goalDecrease = find.byKey(const ValueKey('daily-goal-decrease'));
final goalSave = find.byKey(const ValueKey('daily-goal-save'));
Finder moodChip(String name) => find.byKey(ValueKey('mood-$name'));

/// The handles a test needs after the real `App` is mounted.
typedef EnsayoApp = ({
  SessionBloc session,
  MetricsCubit metrics,
  LogsBloc logs,
});

/// What the stubbed session storage holds, so tests can read or seed it.
class SessionStore {
  PracticeSession? unfinished;
  final logs = <PieceLog>[];
  final finished = <SessionSummary>[];
  var nextId = 1;
}

/// Backs [facade] with an in-memory store that behaves like the real one:
/// start returns the open session, finish turns it into a summary.
SessionStore stubSessionStorage(
  MockISessionFacade facade, {
  List<SessionSummary> finished = const [],
}) {
  final store = SessionStore()..finished.addAll(finished);
  when(facade.getUnfinishedSession()).thenAnswer((_) async => store.unfinished);
  when(facade.startSession(any)).thenAnswer((invocation) async {
    return store.unfinished ??= PracticeSession(
      id: store.nextId++,
      startedAt: invocation.positionalArguments[0] as DateTime,
    );
  });
  when(facade.logPiece(any)).thenAnswer((invocation) async {
    store.logs.add(invocation.positionalArguments[0] as PieceLog);
  });
  when(facade.finishSession(any, any)).thenAnswer((invocation) async {
    final session = store.unfinished!;
    final at = invocation.positionalArguments[1] as DateTime;
    final logs = store.logs.where((log) => log.sessionId == session.id);
    store.finished.insert(
      0,
      SessionSummary(
        id: session.id,
        startedAt: session.startedAt,
        duration: at.difference(session.startedAt),
        pieceCount: logs.length,
        loggedMinutes: logs.fold(0, (sum, log) => sum + log.minutes),
      ),
    );
    store.unfinished = null;
  });
  when(facade.discardSession(any)).thenAnswer((invocation) async {
    final id = invocation.positionalArguments[0] as int;
    store.logs.removeWhere((log) => log.sessionId == id);
    store.unfinished = null;
  });
  when(
    facade.getFinishedSessions(),
  ).thenAnswer((_) async => List.of(store.finished));
  return store;
}

/// A metrics row that keeps saved goals, like the real table.
void stubMetrics(MockIMetricsFacade facade, {int goal = 60}) {
  var current = MetricsData(id: 1, dailyGoalInMinutes: goal);
  when(facade.getMetrics()).thenAnswer((_) async => current);
  when(
    facade.updateDailyGoal(id: anyNamed('id'), minutes: anyNamed('minutes')),
  ).thenAnswer((invocation) async {
    return current = MetricsData(
      id: invocation.namedArguments[#id] as int,
      dailyGoalInMinutes: invocation.namedArguments[#minutes] as int,
    );
  });
}

void stubPlan(MockIPlanFacade facade, List<Piece> pieces) {
  when(facade.getPieces()).thenAnswer((_) async => pieces);
}

/// Mounts the real `App` (router, providers, refresh listener) at the
/// 390 pt design width, with blocs created inside fake-async so their
/// events and `clock.now()` advance with `pump`.
Future<EnsayoApp> pumpEnsayoApp(
  WidgetTester tester, {
  required MockISessionFacade session,
  required MockIPlanFacade plan,
  required MockIMetricsFacade metrics,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  HydratedBloc.storage = _MemoryStorage();
  await getIt.reset();
  addTearDown(getIt.reset);

  // Production injects `const Clock()`; this one follows the test's fake
  // time from the zone the blocs are created in.
  final appClock = Clock(() => clock.now());
  getIt
    ..registerSingleton<FirebaseAnalytics>(MockFirebaseAnalytics())
    ..registerFactory<IPersonalizedTheme>(
      EnsayoThemeLight.new,
      instanceName: kLight,
    )
    ..registerFactory<IPersonalizedTheme>(
      EnsayoThemeDark.new,
      instanceName: kDark,
    )
    ..registerLazySingleton<ThemeCubit>(ThemeCubit.new)
    ..registerLazySingleton<MetricsCubit>(
      () => MetricsCubit(metrics, session, appClock),
    )
    ..registerLazySingleton<PlanBloc>(() => PlanBloc(plan))
    ..registerLazySingleton<SessionBloc>(
      () => SessionBloc(session, plan, appClock),
    )
    ..registerLazySingleton<LogsBloc>(() => LogsBloc(session))
    ..registerFactory<ProgressBloc>(
      () => ProgressBloc(session, metrics, appClock),
    )
    ..registerFactory<SessionLogDetailBloc>(
      () => SessionLogDetailBloc(session),
    );

  // The router is a global; start every test from the Dashboard.
  appRouter.go('/home');
  // A test may mount the app twice (a restart); drop the old providers.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(TranslationProvider(child: const App()));
  await tester.pumpAndSettle();
  return (
    session: getIt<SessionBloc>(),
    metrics: getIt<MetricsCubit>(),
    logs: getIt<LogsBloc>(),
  );
}

/// Scrolls the visible page until [finder] is on screen, then taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  // A lazy list builds far-away children only once scrolled near them.
  if (finder.evaluate().isEmpty) await scrollTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the visible page's list from the top until [finder] is built.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final scrollable = find
      .descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      )
      .first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
  await tester.pumpAndSettle();
}

/// Starts a session from the Dashboard and waits for the session page.
Future<void> startFromDashboard(WidgetTester tester) async {
  await tester.tap(startButton);
  await tester.pumpAndSettle();
}

String textOf(WidgetTester tester, Finder finder) =>
    tester.widget<Text>(finder).data!;

String fieldText(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .controller
    .text;

class _MemoryStorage implements Storage {
  final _values = <String, dynamic>{};

  @override
  dynamic read(String key) => _values[key];

  @override
  Future<void> write(String key, dynamic value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> clear() async => _values.clear();

  @override
  Future<void> close() async {}
}

/// Progress shows the recap above Logs, and its list only builds what is
/// near the screen: scroll to the end so the Logs list is visible.
Future<void> scrollToLogs(WidgetTester tester) async {
  final scrollable = find
      .descendant(
        of: find.byType(ProgressScreen),
        matching: find.byType(Scrollable),
      )
      .first;
  final position = tester.state<ScrollableState>(scrollable).position;
  // The end is estimated until the list is built; repeat until it settles.
  for (var i = 0; i < 5; i++) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    if (position.pixels == position.maxScrollExtent) break;
  }
}
