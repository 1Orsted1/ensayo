import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_details.freezed.dart';

/// A finished session with its saved piece logs, in logging order.
@freezed
abstract class SessionDetails with _$SessionDetails {
  const factory SessionDetails({
    required PracticeSession session,
    @Default(<PieceLog>[]) List<PieceLog> logs,
  }) = _SessionDetails;
}
