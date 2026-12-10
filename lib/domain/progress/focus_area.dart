import 'package:freezed_annotation/freezed_annotation.dart';

part 'focus_area.freezed.dart';

@freezed
abstract class FocusArea with _$FocusArea {
  const factory FocusArea({
    required String title,
    required int minutes,
    int? tempoBpm,
  }) = _FocusArea;
}
