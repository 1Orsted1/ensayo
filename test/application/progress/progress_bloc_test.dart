import 'package:clock/clock.dart';
import 'package:ensayo/application/progress/progress_bloc.dart';
import 'package:ensayo/domain/metrics/metrics_data.dart';
import 'package:ensayo/domain/progress/progress_load_status.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_mocks.dart';
import '../../helpers/progress_fixtures.dart';
import '../../helpers/session_mocks.dart';

void main() {
  test('started loads the recap of the newest finished session', () async {
    final sessionFacade = MockISessionFacade();
    final metricsFacade = MockIMetricsFacade();
    // Sunday 6 Dec 2026, 18:00; sessions on Fri, Sat and Sun make a 3-day streak.
    final clock = Clock.fixed(DateTime(2026, 12, 6, 18));
    final latest = finishedSummary(3, DateTime(2026, 12, 6, 16), minutes: 74);
    final sessions = [
      latest,
      finishedSummary(2, DateTime(2026, 12, 5, 9), minutes: 65),
      finishedSummary(1, DateTime(2026, 12, 4, 9), minutes: 65),
    ];
    when(sessionFacade.getFinishedSessions()).thenAnswer((_) async => sessions);
    when(sessionFacade.getFinishedSessionDetails(3)).thenAnswer(
      (_) async => detailsFor(latest, [
        recapLog('Scales', mood: PieceMood.inspired),
        recapLog('Hanon', mood: PieceMood.calm),
        recapLog('Nocturne', mood: PieceMood.inspired),
      ]),
    );
    when(
      metricsFacade.getMetrics(),
    ).thenAnswer((_) async => const MetricsData(id: 1, dailyGoalInMinutes: 60));
    final bloc = ProgressBloc(sessionFacade, metricsFacade, clock);
    addTearDown(bloc.close);
    final states = <ProgressState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);

    bloc.add(const ProgressEvent.started());
    await pumpEventQueue();

    expect(states.map((s) => s.loadStatus), [
      ProgressLoadStatus.loading,
      ProgressLoadStatus.loaded,
    ]);
    final recap = bloc.state.recap!;
    expect(recap.sessionId, 3);
    expect(recap.startedAt, DateTime(2026, 12, 6, 16));
    expect(recap.totalMinutes, 74);
    expect(recap.goalMinutes, 60);
    expect(recap.streakDays, 3);
    expect(recap.flow, PieceMood.inspired);
    expect(recap.aboveAveragePercent, 14);
    expect(recap.week, hasLength(7));
    verify(sessionFacade.getFinishedSessionDetails(3)).called(1);
    verify(metricsFacade.getMetrics()).called(1);
  });
}
