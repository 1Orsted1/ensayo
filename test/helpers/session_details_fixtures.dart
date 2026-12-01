import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/domain/session/session_summary.dart';

final detailStartedAt = DateTime(2026, 11, 18, 18);

PieceLog savedLog(
  int id, {
  int sessionId = 1,
  String? title,
  PieceMood? mood,
  int minutes = 10,
  int? tempoBpm = 96,
  String? note,
}) => PieceLog(
  id: id,
  sessionId: sessionId,
  songId: id * 10,
  pieceTitle: title ?? 'Piece $id',
  minutes: minutes,
  mood: mood,
  tempoBpm: tempoBpm,
  note: note,
  loggedAt: detailStartedAt.add(Duration(minutes: 10 * id)),
);

SessionDetails finishedDetails(int sessionId, List<PieceLog> logs) =>
    SessionDetails(
      session: PracticeSession(
        id: sessionId,
        startedAt: detailStartedAt,
        endedAt: detailStartedAt.add(const Duration(minutes: 42)),
      ),
      logs: logs,
    );

SessionSummary summaryOf(SessionDetails details) => SessionSummary(
  id: details.session.id,
  startedAt: details.session.startedAt,
  duration: details.session.endedAt!.difference(details.session.startedAt),
  pieceCount: details.logs.length,
  loggedMinutes: details.logs.fold(0, (sum, log) => sum + log.minutes),
);
