import 'package:ensayo/domain/progress/day_activity.dart';
import 'package:ensayo/domain/progress/focus_area.dart';
import 'package:ensayo/domain/progress/recap_rules.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/progress_fixtures.dart';

List<int> _minutesOf(List<DayActivity> week) => [
  for (final day in week) day.minutes,
];

List<(int, int, int)> _datesOf(List<DayActivity> week) => [
  for (final d in week) (d.day.year, d.day.month, d.day.day),
];

void main() {
  group('progress recap adversarial cases', () {
    group('flow', () {
      test('a two-two tie goes to the mood whose last log came last', () {
        expect(
          flowMood(
            inLoggingOrder([
              recapLog('A', mood: PieceMood.calm),
              recapLog('B', mood: PieceMood.proud),
              recapLog('C', mood: PieceMood.proud),
              recapLog('D', mood: PieceMood.calm),
            ]),
          ),
          PieceMood.calm,
        );
      });

      test('no log with a mood, or no logs at all, gives no flow', () {
        expect(
          flowMood(inLoggingOrder([recapLog('A'), recapLog('B')])),
          isNull,
        );
        expect(flowMood(const []), isNull);
      });
    });

    group('focus areas', () {
      test('the same plan piece logged twice merges and keeps the last tempo '
          'it was logged with', () {
        final areas = focusAreasOf(
          inLoggingOrder([
            recapLog('Nocturne', songId: 2, minutes: 10, tempoBpm: 60),
            recapLog('Nocturne', songId: 2, minutes: 15),
          ]),
        );

        expect(areas, const [
          FocusArea(title: 'Nocturne', minutes: 25, tempoBpm: 60),
        ]);
      });

      test('the same title with and without a plan piece stays separate', () {
        final areas = focusAreasOf(
          inLoggingOrder([
            recapLog('Scales', songId: 1, minutes: 12),
            recapLog('Scales', minutes: 8),
            recapLog('Scales', minutes: 5),
          ]),
        );

        expect(areas, const [
          FocusArea(title: 'Scales', minutes: 13),
          FocusArea(title: 'Scales', minutes: 12),
        ]);
      });

      test('a free-practice session has no focus areas', () {
        expect(focusAreasOf(const []), isEmpty);
      });

      test('a 160-character title is kept whole', () {
        final title = 'Ballade ' * 20;
        expect(title.length, 160);

        expect(focusAreasOf(inLoggingOrder([recapLog(title, songId: 4)])), [
          FocusArea(title: title, minutes: 10),
        ]);
      });
    });

    group('above average', () {
      test('earlier sessions all under a minute never divide by zero', () {
        expect(aboveAveragePercent(10, [0, 0, 0]), isNull);
      });

      test('exactly the earlier average is not above it', () {
        expect(aboveAveragePercent(65, [60, 70]), isNull);
      });

      test('the first session ever has nothing to compare against', () {
        final only = finishedSummary(1, DateTime(2026, 12, 6, 9), minutes: 40);

        final recap = buildProgressRecap(
          sessions: [only],
          latest: detailsFor(only, const []),
          goalMinutes: 30,
          now: DateTime(2026, 12, 6, 18),
        );

        expect(recap!.aboveAveragePercent, isNull);
        expect(recap.flow, isNull);
        expect(recap.focusAreas, isEmpty);
      });
    });

    group('week', () {
      test('a session from 23:50 Tuesday to 00:20 Wednesday counts on '
          'Tuesday', () {
        final week = weekActivity([
          finishedSummary(1, DateTime(2026, 12, 1, 23, 50), minutes: 30),
        ], DateTime(2026, 12, 6, 18));

        expect(_minutesOf(week), [0, 30, 0, 0, 0, 0, 0]);
      });

      for (final now in [
        DateTime(2026, 3, 29, 12), // EU spring forward (Sun)
        DateTime(2026, 3, 8, 12), // US spring forward (Sun)
        DateTime(2026, 10, 25, 12), // EU fall back (Sun)
        DateTime(2026, 11, 1, 12), // US fall back (Sun), week spans months
      ]) {
        test('a DST week on ${now.month}/${now.day} still has seven '
            'consecutive calendar days, Monday first', () {
          final monday = DateTime(now.year, now.month, now.day - 6, 20);
          final week = weekActivity([
            finishedSummary(1, monday, minutes: 25),
            finishedSummary(
              2,
              DateTime(now.year, now.month, now.day, 1, 30),
              minutes: 40,
            ),
          ], now);

          final expected = [
            for (var i = 0; i < 7; i++)
              DateTime(monday.year, monday.month, monday.day + i),
          ];
          expect(_datesOf(week), [
            for (final d in expected) (d.year, d.month, d.day),
          ]);
          expect(week.first.day.weekday, DateTime.monday);
          expect(_minutesOf(week), [25, 0, 0, 0, 0, 0, 40]);
          expect(week.last.isToday, isTrue);
        });
      }

      test('last week\'s sessions leave every bar empty, but the recap still '
          'describes the latest one', () {
        final lastSaturday = finishedSummary(
          1,
          DateTime(2026, 11, 28, 10),
          minutes: 50,
        );

        final recap = buildProgressRecap(
          sessions: [lastSaturday],
          latest: detailsFor(lastSaturday, const []),
          goalMinutes: 30,
          now: DateTime(2026, 12, 6, 18),
        );

        expect(recap!.sessionId, 1);
        expect(recap.totalMinutes, 50);
        expect(recap.streakDays, 0);
        expect(_minutesOf(recap.week), List.filled(7, 0));
      });

      test('a future-dated session is not counted in the week', () {
        final week = weekActivity([
          finishedSummary(1, DateTime(2026, 12, 5, 9), minutes: 20),
          // Device clock was ahead when this one was saved.
          finishedSummary(2, DateTime(2026, 12, 6, 9), minutes: 45),
        ], DateTime(2026, 12, 5, 18));

        expect(_minutesOf(week), [0, 0, 0, 0, 0, 20, 0]);
        expect(week[5].isToday, isTrue);
      });
    });

    group('recap', () {
      test('a latest session missing from the summaries gives no recap', () {
        final listed = finishedSummary(1, DateTime(2026, 12, 5, 9));
        final stale = finishedSummary(2, DateTime(2026, 12, 6, 9));

        expect(
          buildProgressRecap(
            sessions: [listed],
            latest: detailsFor(stale, const []),
            goalMinutes: 30,
            now: DateTime(2026, 12, 6, 18),
          ),
          isNull,
        );
      });

      test('a session under one minute shows 0 min and no comparison', () {
        final blip = finishedSummary(
          2,
          DateTime(2026, 12, 6, 17),
          duration: const Duration(seconds: 59),
        );

        final recap = buildProgressRecap(
          sessions: [blip, finishedSummary(1, DateTime(2026, 12, 5, 9))],
          latest: detailsFor(blip, const []),
          goalMinutes: 30,
          now: DateTime(2026, 12, 6, 18),
        );

        expect(recap!.totalMinutes, 0);
        expect(recap.aboveAveragePercent, isNull);
        expect(recap.week.last.minutes, 0);
      });
    });
  });
}
