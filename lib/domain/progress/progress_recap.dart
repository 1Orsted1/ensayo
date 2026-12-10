import 'package:ensayo/domain/progress/day_activity.dart';
import 'package:ensayo/domain/progress/focus_area.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'progress_recap.freezed.dart';

@freezed
abstract class ProgressRecap with _$ProgressRecap {
  const factory ProgressRecap({
    required int sessionId,
    required DateTime startedAt,

    /// Wall-clock `duration.inMinutes`, so it matches the session's Logs tile.
    required int totalMinutes,

    /// Null hides the chip: only above-average sessions are compared.
    int? aboveAveragePercent,
    required int goalMinutes,
    required int streakDays,

    /// Null hides the flow card: no log in the session has a mood.
    PieceMood? flow,
    @Default(<FocusArea>[]) List<FocusArea> focusAreas,

    /// Always seven days, Monday first.
    required List<DayActivity> week,
  }) = _ProgressRecap;
}
