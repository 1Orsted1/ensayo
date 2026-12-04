part of 'session_log_detail_bloc.dart';

@freezed
abstract class SessionLogDetailState with _$SessionLogDetailState {
  const factory SessionLogDetailState({
    int? sessionId,
    SessionDetails? details,
    @Default(SessionLogDetailLoadStatus.loading)
    SessionLogDetailLoadStatus loadStatus,
    @Default(SessionLogDetailActionStatus.idle)
    SessionLogDetailActionStatus actionStatus,
  }) = _SessionLogDetailState;
}
