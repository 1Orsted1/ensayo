import 'package:ensayo/domain/metrics/streak.dart';
import 'package:ensayo/domain/progress/day_activity.dart';
import 'package:ensayo/domain/progress/focus_area.dart';
import 'package:ensayo/domain/progress/progress_recap.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/domain/session/session_summary.dart';

/// A tie goes to the mood logged last. The flow bar relies on [PieceMood]'s
/// declared order (tough → proud), so reordering the enum changes it.
PieceMood? flowMood(List<PieceLog> logsInOrder) {
  final counts = <PieceMood, int>{};
  final lastSeen = <PieceMood, int>{};
  for (var i = 0; i < logsInOrder.length; i++) {
    final mood = logsInOrder[i].mood;
    if (mood == null) continue;
    counts[mood] = (counts[mood] ?? 0) + 1;
    lastSeen[mood] = i;
  }

  PieceMood? best;
  for (final mood in counts.keys) {
    if (best == null ||
        counts[mood]! > counts[best]! ||
        (counts[mood] == counts[best] && lastSeen[mood]! > lastSeen[best]!)) {
      best = mood;
    }
  }
  return best;
}

/// One row per piece, most minutes first, ties in logging order.
List<FocusArea> focusAreasOf(List<PieceLog> logsInOrder) {
  // Title-only logs are keyed apart from plan pieces, so an off-plan piece
  // never merges into a song's row even when the titles match.
  final groups = <(int?, String?), FocusArea>{};
  for (final log in logsInOrder) {
    final key = log.songId != null
        ? (log.songId, null)
        : (null, log.pieceTitle);
    final current = groups[key];
    groups[key] = FocusArea(
      title: log.pieceTitle,
      minutes: (current?.minutes ?? 0) + log.minutes,
      tempoBpm: log.tempoBpm ?? current?.tempoBpm,
    );
  }

  // List.sort isn't stable, so first appearance breaks ties explicitly.
  final ordered = groups.values.indexed.toList()
    ..sort((a, b) {
      final byMinutes = b.$2.minutes.compareTo(a.$2.minutes);
      return byMinutes != 0 ? byMinutes : a.$1.compareTo(b.$1);
    });
  return [for (final (_, area) in ordered) area];
}

/// Rounded percent the latest session beats the earlier average by, or null
/// when it doesn't (the recap never shows a negative comparison).
int? aboveAveragePercent(int latestMinutes, List<int> earlierMinutes) {
  if (earlierMinutes.isEmpty) return null;
  final average =
      earlierMinutes.fold<int>(0, (sum, m) => sum + m) / earlierMinutes.length;
  if (average <= 0 || latestMinutes <= average) return null;

  final percent = ((latestMinutes - average) / average * 100).round();
  return percent == 0 ? null : percent;
}

/// Minutes per day for the current Monday-start local week, always 7 days.
List<DayActivity> weekActivity(
  Iterable<SessionSummary> sessions,
  DateTime now,
) {
  final today = _calendarDay(now);
  // Calendar arithmetic rather than Duration(days:) keeps DST days intact.
  final monday = DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - 1),
  );
  final days = [
    for (var i = 0; i < 7; i++)
      DateTime(monday.year, monday.month, monday.day + i),
  ];

  final minutesByDay = <DateTime, int>{};
  for (final session in sessions) {
    final day = _calendarDay(session.startedAt);
    if (day.isAfter(today)) continue;
    minutesByDay[day] = (minutesByDay[day] ?? 0) + session.duration.inMinutes;
  }

  return [
    for (final day in days)
      DayActivity(
        day: day,
        minutes: minutesByDay[day] ?? 0,
        isToday: day == today,
      ),
  ];
}

/// Recap of [latest], or null when [sessions] doesn't contain it.
///
/// [sessions] are all finished sessions, newest first.
ProgressRecap? buildProgressRecap({
  required List<SessionSummary> sessions,
  required SessionDetails latest,
  required int goalMinutes,
  required DateTime now,
}) {
  final latestId = latest.session.id;
  final summary = sessions.where((s) => s.id == latestId).firstOrNull;
  if (summary == null) return null;

  final totalMinutes = summary.duration.inMinutes;
  final earlierMinutes = [
    for (final s in sessions)
      if (s.id != latestId) s.duration.inMinutes,
  ];

  return ProgressRecap(
    sessionId: latestId,
    startedAt: summary.startedAt,
    totalMinutes: totalMinutes,
    aboveAveragePercent: aboveAveragePercent(totalMinutes, earlierMinutes),
    goalMinutes: goalMinutes,
    streakDays: computeStreak(sessions.map((s) => s.startedAt), now),
    flow: flowMood(latest.logs),
    focusAreas: focusAreasOf(latest.logs),
    week: weekActivity(sessions, now),
  );
}

DateTime _calendarDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}
