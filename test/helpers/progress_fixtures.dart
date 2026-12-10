import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/practice_session.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/domain/session/session_summary.dart';

/// A finished session summary; [duration] wins over [minutes] when given.
SessionSummary finishedSummary(
  int id,
  DateTime startedAt, {
  int minutes = 30,
  Duration? duration,
}) => SessionSummary(
  id: id,
  startedAt: startedAt,
  duration: duration ?? Duration(minutes: minutes),
  pieceCount: 0,
  loggedMinutes: 0,
);

/// Wrap lists in [inLoggingOrder] so `loggedAt` agrees with list order.
PieceLog recapLog(
  String title, {
  int? songId,
  int minutes = 10,
  PieceMood? mood,
  int? tempoBpm,
  int sessionId = 1,
}) => PieceLog(
  sessionId: sessionId,
  songId: songId,
  pieceTitle: title,
  minutes: minutes,
  mood: mood,
  tempoBpm: tempoBpm,
  loggedAt: DateTime(2026, 12, 6, 16),
);

/// Gives each log a distinct `loggedAt` matching its position.
List<PieceLog> inLoggingOrder(List<PieceLog> logs) => [
  for (var i = 0; i < logs.length; i++)
    logs[i].copyWith(loggedAt: DateTime(2026, 12, 6, 16, i)),
];

SessionDetails detailsFor(SessionSummary summary, List<PieceLog> logs) =>
    SessionDetails(
      session: PracticeSession(
        id: summary.id,
        startedAt: summary.startedAt,
        endedAt: summary.startedAt.add(summary.duration),
      ),
      logs: inLoggingOrder([
        for (final log in logs) log.copyWith(sessionId: summary.id),
      ]),
    );
