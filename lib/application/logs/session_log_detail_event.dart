part of 'session_log_detail_bloc.dart';

@freezed
abstract class SessionLogDetailEvent with _$SessionLogDetailEvent {
  /// Also dispatched to retry after a load failure.
  const factory SessionLogDetailEvent.started(int sessionId) = _Started;

  /// A null mood clears the saved assignment.
  const factory SessionLogDetailEvent.moodSaved({
    required int logId,
    required PieceMood? mood,
  }) = _MoodSaved;
}
