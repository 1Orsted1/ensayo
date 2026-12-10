import 'package:ensayo/domain/progress/day_activity.dart';
import 'package:ensayo/domain/progress/focus_area.dart';
import 'package:ensayo/domain/progress/recap_rules.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/progress_fixtures.dart';

/// Sunday 6 Dec 2026, 18:00 local: the week runs Mon 30 Nov – Sun 6 Dec.
final _now = DateTime(2026, 12, 6, 18);

List<int> _minutesOf(List<DayActivity> week) => [
  for (final day in week) day.minutes,
];

void main() {
  group('progress recap', () {
    test('a realistic week builds the full recap of the latest session', () {
      final latest = finishedSummary(5, DateTime(2026, 12, 6, 16), minutes: 74);
      // Earlier sessions average 65 min; 29 Nov is outside this week.
      final sessions = [
        latest,
        finishedSummary(4, DateTime(2026, 12, 5, 9), minutes: 60),
        finishedSummary(3, DateTime(2026, 12, 4, 19), minutes: 70),
        finishedSummary(2, DateTime(2026, 12, 3, 7), minutes: 65),
        finishedSummary(1, DateTime(2026, 11, 29, 10), minutes: 65),
      ];
      final details = detailsFor(latest, [
        recapLog('Scales', songId: 1, minutes: 19, mood: PieceMood.inspired),
        recapLog(
          'Chopin Nocturne',
          songId: 2,
          minutes: 35,
          mood: PieceMood.calm,
        ),
        recapLog(
          'Hanon',
          songId: 3,
          minutes: 20,
          tempoBpm: 110,
          mood: PieceMood.inspired,
        ),
      ]);

      final recap = buildProgressRecap(
        sessions: sessions,
        latest: details,
        goalMinutes: 60,
        now: _now,
      );

      expect(recap, isNotNull);
      expect(recap!.sessionId, 5);
      expect(recap.startedAt, DateTime(2026, 12, 6, 16));
      expect(recap.totalMinutes, 74);
      expect(recap.goalMinutes, 60);
      expect(recap.streakDays, 4);
      expect(recap.aboveAveragePercent, 14);
      expect(recap.flow, PieceMood.inspired);
      expect(recap.focusAreas, const [
        FocusArea(title: 'Chopin Nocturne', minutes: 35),
        FocusArea(title: 'Hanon', minutes: 20, tempoBpm: 110),
        FocusArea(title: 'Scales', minutes: 19),
      ]);
      expect(_minutesOf(recap.week), [0, 0, 0, 65, 70, 60, 74]);
      expect(recap.week.last.isToday, isTrue);
    });

    test('flow is the most frequent mood, ignoring logs without one', () {
      expect(
        flowMood(
          inLoggingOrder([
            recapLog('A', mood: PieceMood.inspired),
            recapLog('B', mood: PieceMood.calm),
            recapLog('C', mood: PieceMood.inspired),
          ]),
        ),
        PieceMood.inspired,
      );
      expect(
        flowMood(
          inLoggingOrder([
            recapLog('A'),
            recapLog('B', mood: PieceMood.tough),
            recapLog('C'),
          ]),
        ),
        PieceMood.tough,
      );
    });

    test('flow tie goes to the mood logged most recently', () {
      expect(
        flowMood(
          inLoggingOrder([
            recapLog('A', mood: PieceMood.calm),
            recapLog('B', mood: PieceMood.proud),
          ]),
        ),
        PieceMood.proud,
      );
    });

    test('focus areas merge the same plan piece and order by minutes, ties in '
        'logging order', () {
      final areas = focusAreasOf(
        inLoggingOrder([
          recapLog('Etude', songId: 7, minutes: 10, tempoBpm: 80),
          recapLog('Scales', songId: 1, minutes: 25),
          recapLog('Arpeggios', minutes: 25),
          recapLog('Etude', songId: 7, minutes: 15, tempoBpm: 92),
        ]),
      );

      // Etude was logged first, so it leads the 25-minute tie.
      expect(areas, const [
        FocusArea(title: 'Etude', minutes: 25, tempoBpm: 92),
        FocusArea(title: 'Scales', minutes: 25),
        FocusArea(title: 'Arpeggios', minutes: 25),
      ]);
    });

    test('above average is the rounded whole-percent increase', () {
      expect(aboveAveragePercent(74, [60, 70, 65]), 14);
    });

    test('above average is hidden at or below the earlier average', () {
      expect(aboveAveragePercent(74, [80, 80]), isNull);
      expect(aboveAveragePercent(74, []), isNull);
    });

    test('week buckets minutes per local day, Monday first, today flagged', () {
      final week = weekActivity([
        finishedSummary(1, DateTime(2026, 11, 30, 8), minutes: 20),
        finishedSummary(2, DateTime(2026, 12, 1, 9), minutes: 30),
        finishedSummary(3, DateTime(2026, 12, 1, 20), minutes: 15),
        finishedSummary(4, DateTime(2026, 12, 3, 18), minutes: 45),
        finishedSummary(5, DateTime(2026, 12, 6, 7), minutes: 60),
      ], _now);

      expect(week, hasLength(7));
      expect(week.first.day.weekday, DateTime.monday);
      expect(
        [for (final d in week) (d.day.year, d.day.month, d.day.day)],
        [
          (2026, 11, 30),
          (2026, 12, 1),
          (2026, 12, 2),
          (2026, 12, 3),
          (2026, 12, 4),
          (2026, 12, 5),
          (2026, 12, 6),
        ],
      );
      expect(_minutesOf(week), [20, 45, 0, 45, 0, 0, 60]);
      expect(
        [for (final d in week) d.isToday],
        [false, false, false, false, false, false, true],
      );
    });
  });
}
