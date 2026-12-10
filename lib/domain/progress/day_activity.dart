import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_activity.freezed.dart';

@freezed
abstract class DayActivity with _$DayActivity {
  const factory DayActivity({
    required DateTime day,
    required int minutes,
    required bool isToday,
  }) = _DayActivity;
}
