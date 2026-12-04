import 'package:ensayo/domain/logs/session_log_detail_action_status.dart';
import 'package:ensayo/domain/logs/session_log_detail_load_status.dart';
import 'package:ensayo/domain/session/i_session_facade.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'session_log_detail_bloc.freezed.dart';
part 'session_log_detail_event.dart';
part 'session_log_detail_state.dart';

/// Route-scoped: one finished session's details and its saved-mood edits.
/// Summary stats never change here, so nothing else needs a refresh.
@injectable
class SessionLogDetailBloc
    extends Bloc<SessionLogDetailEvent, SessionLogDetailState> {
  SessionLogDetailBloc(this._facade) : super(const SessionLogDetailState()) {
    on<_Started>(_onStarted);
    on<_MoodSaved>(_onMoodSaved);
  }

  final ISessionFacade _facade;
  var _loading = false;

  bool get _busy =>
      _loading || state.actionStatus == SessionLogDetailActionStatus.inProgress;

  Future<void> _onStarted(
    _Started event,
    Emitter<SessionLogDetailState> emit,
  ) async {
    // An overlapping load could land after a save and undo it on screen.
    if (_busy) return;
    _loading = true;
    emit(
      state.copyWith(
        sessionId: event.sessionId,
        loadStatus: SessionLogDetailLoadStatus.loading,
      ),
    );
    try {
      final details = await _facade.getFinishedSessionDetails(event.sessionId);
      emit(
        state.copyWith(
          details: details,
          loadStatus: details == null
              ? SessionLogDetailLoadStatus.notFound
              : SessionLogDetailLoadStatus.loaded,
        ),
      );
    } catch (e, s) {
      addError(e, s);
      emit(state.copyWith(loadStatus: SessionLogDetailLoadStatus.failure));
    } finally {
      _loading = false;
    }
  }

  Future<void> _onMoodSaved(
    _MoodSaved event,
    Emitter<SessionLogDetailState> emit,
  ) async {
    final details = state.details;
    if (_busy ||
        state.loadStatus != SessionLogDetailLoadStatus.loaded ||
        details == null ||
        !details.logs.any((log) => log.id == event.logId)) {
      return;
    }

    emit(state.copyWith(actionStatus: SessionLogDetailActionStatus.inProgress));
    try {
      final saved = await _facade.updatePieceMood(
        logId: event.logId,
        mood: event.mood,
      );
      final current = state.details!;
      emit(
        state.copyWith(
          details: current.copyWith(
            logs: [
              for (final log in current.logs)
                if (log.id == event.logId) saved else log,
            ],
          ),
          actionStatus: SessionLogDetailActionStatus.idle,
        ),
      );
    } catch (e, s) {
      addError(e, s);
      emit(state.copyWith(actionStatus: SessionLogDetailActionStatus.failure));
    }
  }
}
