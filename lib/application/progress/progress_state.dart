part of 'progress_bloc.dart';

@freezed
abstract class ProgressState with _$ProgressState {
  /// `loaded` with a null [recap] means no finished session exists yet.
  const factory ProgressState({
    @Default(ProgressLoadStatus.initial) ProgressLoadStatus loadStatus,
    ProgressRecap? recap,
  }) = _ProgressState;
}
