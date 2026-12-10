import 'package:clock/clock.dart';
import 'package:ensayo/domain/metrics/i_metrics_facade.dart';
import 'package:ensayo/domain/progress/progress_load_status.dart';
import 'package:ensayo/domain/progress/progress_recap.dart';
import 'package:ensayo/domain/progress/recap_rules.dart';
import 'package:ensayo/domain/session/i_session_facade.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'progress_bloc.freezed.dart';
part 'progress_event.dart';
part 'progress_state.dart';

@injectable
class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  ProgressBloc(this._sessionFacade, this._metricsFacade, this._clock)
    : super(const ProgressState()) {
    on<_Started>(_onStarted);
  }

  final ISessionFacade _sessionFacade;
  final IMetricsFacade _metricsFacade;
  final Clock _clock;
  // Bloc runs events concurrently, so only the newest refresh may emit.
  var _loadGeneration = 0;

  Future<void> _onStarted(_Started event, Emitter<ProgressState> emit) async {
    final generation = ++_loadGeneration;
    bool isStale() => generation != _loadGeneration;

    emit(state.copyWith(loadStatus: ProgressLoadStatus.loading));
    try {
      final sessions = await _sessionFacade.getFinishedSessions();
      if (isStale()) return;
      if (sessions.isEmpty) {
        emit(
          state.copyWith(loadStatus: ProgressLoadStatus.loaded, recap: null),
        );
        return;
      }

      final latestId = sessions.first.id;
      final latest = await _sessionFacade.getFinishedSessionDetails(latestId);
      if (isStale()) return;
      if (latest == null) {
        throw StateError('Finished session $latestId has no details');
      }

      final metrics = await _metricsFacade.getMetrics();
      if (isStale()) return;
      final recap = buildProgressRecap(
        sessions: sessions,
        latest: latest,
        goalMinutes: metrics.dailyGoalInMinutes,
        now: _clock.now(),
      );
      if (recap == null) {
        throw StateError('Session $latestId is missing from finished sessions');
      }

      emit(state.copyWith(loadStatus: ProgressLoadStatus.loaded, recap: recap));
    } catch (e, s) {
      if (isStale()) return;
      addError(e, s);
      // A partial recap could show wrong targets, so the whole recap fails.
      emit(state.copyWith(loadStatus: ProgressLoadStatus.failure, recap: null));
    }
  }
}
