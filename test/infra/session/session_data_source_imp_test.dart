import 'package:drift/native.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/infra/app_database.dart';
import 'package:ensayo/infra/plan/plan_data_source_imp.dart';
import 'package:ensayo/infra/session/session_data_source_imp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SessionDataSourceImp dataSource;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dataSource = SessionDataSourceImp(dataBase: db);
  });
  tearDown(() => db.close());

  // Design: Session data source behavior test.
  test('starting, logging two pieces and finishing produces the complete '
      'session summary with the summed logged minutes', () async {
    final plan = PlanDataSourceImp(dataBase: db);
    final nocturne = await plan.savePiece(const Piece(title: 'Nocturne'));
    final etude = await plan.savePiece(const Piece(title: 'Etude'));
    final startedAt = DateTime(2026, 11, 14, 18, 5);
    final firstLoggedAt = DateTime(2026, 11, 14, 18, 20);
    final lastLoggedAt = DateTime(2026, 11, 14, 18, 35);

    final session = await dataSource.startSession(startedAt);
    await dataSource.logPiece(
      PieceLog(
        sessionId: session.id,
        songId: nocturne.id,
        pieceTitle: nocturne.title,
        minutes: 15,
        mood: PieceMood.inspired,
        tempoBpm: 120,
        note: 'Rubato breathing',
        loggedAt: firstLoggedAt,
      ),
    );
    await dataSource.logPiece(
      PieceLog(
        sessionId: session.id,
        songId: etude.id,
        pieceTitle: etude.title,
        minutes: 10,
        mood: PieceMood.calm,
        loggedAt: lastLoggedAt,
      ),
    );

    final unfinished = await dataSource.getUnfinishedSession();
    expect(unfinished?.id, session.id);
    expect(unfinished?.completedCount, 2);
    expect(unfinished?.loggedSongIds, {nocturne.id, etude.id});
    expect(unfinished?.lastLoggedAt, lastLoggedAt);

    await dataSource.finishSession(session.id, DateTime(2026, 11, 14, 18, 47));

    expect(await dataSource.getUnfinishedSession(), isNull);
    expect(await dataSource.getFinishedSessions(), [
      SessionSummary(
        id: session.id,
        startedAt: startedAt,
        duration: const Duration(minutes: 42),
        pieceCount: 2,
        loggedMinutes: 25,
      ),
    ]);
  });

  // Design: Proposed saved-mood data source behavior test.
  test(
    'a finished session with all five moods and an empty one reads back '
    'in logging order, and assign, change and clear touch only the mood',
    () async {
      final startedAt = DateTime(2026, 11, 18, 18);
      final session = await dataSource.startSession(startedAt);
      final moods = <PieceMood?>[...PieceMood.values, null];
      for (final (index, mood) in moods.indexed) {
        await dataSource.logPiece(
          PieceLog(
            sessionId: session.id,
            songId: index + 1,
            pieceTitle: 'Piece $index',
            minutes: 5 + index,
            mood: mood,
            tempoBpm: 90 + index,
            note: 'note $index',
            loggedAt: startedAt.add(Duration(minutes: 5 * (index + 1))),
          ),
        );
      }
      final endedAt = DateTime(2026, 11, 18, 18, 40);
      await dataSource.finishSession(session.id, endedAt);
      final summariesBefore = await dataSource.getFinishedSessions();

      final details = await dataSource.getFinishedSessionDetails(session.id);

      expect(details, isNotNull);
      expect(details!.session.id, session.id);
      expect(details.session.startedAt, startedAt);
      expect(details.session.endedAt, endedAt);
      expect(details.logs.map((log) => log.mood), moods);
      expect(details.logs.map((log) => log.pieceTitle), [
        for (var i = 0; i < moods.length; i++) 'Piece $i',
      ]);
      expect(details.logs.every((log) => log.id != null), isTrue);
      expect(
        details.logs.map((log) => log.id).toSet(),
        hasLength(moods.length),
      );

      final calm = details.logs[2];
      final empty = details.logs[5];
      final proud = details.logs[4];

      // Assign a previously empty log.
      final assigned = await dataSource.updatePieceMood(
        logId: empty.id!,
        mood: PieceMood.inspired,
      );
      expect(assigned, empty.copyWith(mood: PieceMood.inspired));

      // Change an existing mood.
      final changed = await dataSource.updatePieceMood(
        logId: calm.id!,
        mood: PieceMood.proud,
      );
      expect(changed, calm.copyWith(mood: PieceMood.proud));

      // Clear a mood: the log stays.
      final cleared = await dataSource.updatePieceMood(
        logId: proud.id!,
        mood: null,
      );
      expect(cleared, proud.copyWith(mood: null));

      final after = await dataSource.getFinishedSessionDetails(session.id);
      expect(after!.logs, [
        for (final log in details.logs)
          if (log.id == empty.id)
            assigned
          else if (log.id == calm.id)
            changed
          else if (log.id == proud.id)
            cleared
          else
            log,
      ]);
      expect(after.session, details.session);
      expect(await dataSource.getFinishedSessions(), summariesBefore);
      expect(summariesBefore.single.pieceCount, moods.length);
      expect(
        summariesBefore.single.loggedMinutes,
        [for (var i = 0; i < moods.length; i++) 5 + i].reduce((a, b) => a + b),
      );
    },
  );
}
