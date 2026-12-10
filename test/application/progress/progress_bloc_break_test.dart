import 'dart:async';

import 'package:clock/clock.dart';
import 'package:ensayo/application/progress/progress_bloc.dart';
import 'package:ensayo/domain/metrics/metrics_data.dart';
import 'package:ensayo/domain/progress/progress_load_status.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_mocks.dart';
import '../../helpers/progress_fixtures.dart';
import '../../helpers/session_mocks.dart';

void main() {
  late MockISessionFacade sessionFacade;
  late MockIMetricsFacade metricsFacade;
  late ProgressBloc bloc;
  late List<ProgressState> states;

  final latest = finishedSummary(2, DateTime(2026, 12, 6, 16), minutes: 45);
  const metrics = MetricsData(id: 1, dailyGoalInMinutes: 60);

  void stubHappyLoad() {
    when(sessionFacade.getFinishedSessions()).thenAnswer((_) async => [latest]);
    when(
      sessionFacade.getFinishedSessionDetails(2),
    ).thenAnswer((_) async => detailsFor(latest, [recapLog('Scales')]));
    when(metricsFacade.getMetrics()).thenAnswer((_) async => metrics);
  }

  Future<void> start() async {
    bloc.add(const ProgressEvent.started());
    await pumpEventQueue();
  }

  setUp(() {
    sessionFacade = MockISessionFacade();
    metricsFacade = MockIMetricsFacade();
    bloc = ProgressBloc(
      sessionFacade,
      metricsFacade,
      Clock.fixed(DateTime(2026, 12, 6, 18)),
    );
    states = [];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    addTearDown(bloc.close);
  });

  test('first run with no finished sessions loads an empty recap', () async {
    when(sessionFacade.getFinishedSessions()).thenAnswer((_) async => []);

    await start();

    expect(bloc.state.loadStatus, ProgressLoadStatus.loaded);
    expect(bloc.state.recap, isNull);
    verifyNever(sessionFacade.getFinishedSessionDetails(any));
    verifyNever(metricsFacade.getMetrics());
  });

  test('latest session vanishing before its details load fails', () async {
    when(sessionFacade.getFinishedSessions()).thenAnswer((_) async => [latest]);
    when(
      sessionFacade.getFinishedSessionDetails(2),
    ).thenAnswer((_) async => null);
    when(metricsFacade.getMetrics()).thenAnswer((_) async => metrics);

    await start();

    expect(bloc.state.loadStatus, ProgressLoadStatus.failure);
    expect(bloc.state.recap, isNull);
  });

  test('daily goal read failing on refresh clears the stale recap', () async {
    stubHappyLoad();
    await start();
    expect(bloc.state.recap?.sessionId, 2);

    when(
      metricsFacade.getMetrics(),
    ).thenAnswer((_) async => throw StateError('db locked'));
    await start();

    expect(bloc.state.loadStatus, ProgressLoadStatus.failure);
    expect(bloc.state.recap, isNull);
  });

  test('reading sessions failing shows failure', () async {
    when(
      sessionFacade.getFinishedSessions(),
    ).thenAnswer((_) async => throw StateError('db closed'));

    await start();

    expect(bloc.state.loadStatus, ProgressLoadStatus.failure);
    expect(bloc.state.recap, isNull);
    verifyNever(metricsFacade.getMetrics());
  });

  test('retry after a failed read loads the recap', () async {
    when(
      sessionFacade.getFinishedSessions(),
    ).thenAnswer((_) async => throw StateError('db closed'));
    await start();
    expect(bloc.state.loadStatus, ProgressLoadStatus.failure);

    stubHappyLoad();
    await start();

    expect(bloc.state.loadStatus, ProgressLoadStatus.loaded);
    expect(bloc.state.recap?.sessionId, 2);
    expect(bloc.state.recap?.goalMinutes, 60);
  });

  test('overlapping refreshes keep only the newest result', () async {
    final older = finishedSummary(1, DateTime(2026, 12, 5, 9), minutes: 20);
    final firstLoad = Completer<List<SessionSummary>>();
    final secondLoad = Completer<List<SessionSummary>>();
    final loads = [firstLoad, secondLoad];
    when(
      sessionFacade.getFinishedSessions(),
    ).thenAnswer((_) => loads.removeAt(0).future);
    when(sessionFacade.getFinishedSessionDetails(any)).thenAnswer((inv) async {
      final id = inv.positionalArguments.first as int;
      final summary = id == 2 ? latest : older;
      return detailsFor(summary, [recapLog('Scales')]) as SessionDetails?;
    });
    when(metricsFacade.getMetrics()).thenAnswer((_) async => metrics);

    bloc.add(const ProgressEvent.started());
    bloc.add(const ProgressEvent.started());
    await pumpEventQueue();

    // The second refresh sees the newer session and answers first.
    secondLoad.complete([latest, older]);
    await pumpEventQueue();
    // The first refresh answers late with data from before session 2.
    firstLoad.complete([older]);
    await pumpEventQueue();

    expect(bloc.state.loadStatus, ProgressLoadStatus.loaded);
    expect(bloc.state.recap?.sessionId, 2);
    expect(states.where((s) => s.recap?.sessionId == 1), isEmpty);
  });
}
