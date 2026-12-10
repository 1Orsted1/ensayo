part of 'progress_bloc.dart';

@freezed
abstract class ProgressEvent with _$ProgressEvent {
  /// Also dispatched to retry after a failure and to refresh after a change.
  const factory ProgressEvent.started() = _Started;
}
