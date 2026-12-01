import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/domain/session/session_summary.dart';

abstract class ISessionDataSource {
  /// The newest unfinished session, if any.
  Future<PracticeSession?> getUnfinishedSession();

  /// Returns an existing unfinished session instead of creating another one.
  Future<PracticeSession> startSession(DateTime at);

  Future<void> logPiece(PieceLog log);

  Future<void> finishSession(int id, DateTime at);

  Future<void> discardSession(int id);

  /// Finished sessions, newest first.
  Future<List<SessionSummary>> getFinishedSessions();

  /// Null when the session is missing, discarded or still in progress.
  Future<SessionDetails?> getFinishedSessionDetails(int sessionId);

  /// Changes only the mood of a finished session's log; null clears it.
  /// Throws [StateError] when the log is missing or its session is unfinished.
  Future<PieceLog> updatePieceMood({
    required int logId,
    required PieceMood? mood,
  });
}
