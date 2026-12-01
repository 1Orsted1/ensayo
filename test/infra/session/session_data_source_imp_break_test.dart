import 'package:drift/native.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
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

  test(
    'starting twice returns the same unfinished session and its logs',
    () async {
      final startedAt = DateTime(2026, 11, 14, 9);
      final first = await dataSource.startSession(startedAt);
      final loggedAt = DateTime(2026, 11, 14, 9, 12);
      await dataSource.logPiece(
        PieceLog(
          sessionId: first.id,
          songId: 7,
          pieceTitle: 'Gigue',
          minutes: 12,
          loggedAt: loggedAt,
        ),
      );

      final second = await dataSource.startSession(
        DateTime(2026, 11, 14, 9, 20),
      );

      expect(
        second,
        first.copyWith(
          completedCount: 1,
          loggedSongIds: {7},
          lastLoggedAt: loggedAt,
        ),
      );
      expect(await db.select(db.practiceSessions).get(), hasLength(1));
      expect(await dataSource.getUnfinishedSession(), second);
    },
  );

  test('discarding deletes the session and logs, and unfinished or discarded '
      'sessions stay out of summaries', () async {
    final discarded = await dataSource.startSession(DateTime(2026, 11, 13, 8));
    await dataSource.logPiece(
      PieceLog(
        sessionId: discarded.id,
        pieceTitle: 'Nocturne',
        minutes: 8,
        loggedAt: DateTime(2026, 11, 13, 8, 8),
      ),
    );

    await dataSource.discardSession(discarded.id);

    expect(await db.select(db.practiceLogs).get(), isEmpty);
    expect(await db.select(db.practiceSessions).get(), isEmpty);
    expect(await dataSource.getFinishedSessions(), isEmpty);

    await dataSource.startSession(DateTime(2026, 11, 14, 8));

    expect(await dataSource.getFinishedSessions(), isEmpty);
  });

  test('finishing a missing session id reports failure', () async {
    await expectLater(
      dataSource.finishSession(404, DateTime(2026, 11, 14, 10)),
      throwsA(anything),
    );

    expect(await dataSource.getFinishedSessions(), isEmpty);
  });

  test(
    'finishing an already-finished session throws and keeps its end time',
    () async {
      final session = await dataSource.startSession(DateTime(2026, 11, 14, 9));
      final endedAt = DateTime(2026, 11, 14, 9, 30);
      await dataSource.finishSession(session.id, endedAt);

      await expectLater(
        dataSource.finishSession(session.id, DateTime(2026, 11, 14, 11)),
        throwsA(isA<StateError>()),
      );

      final stored = (await db.select(db.practiceSessions).get()).single;
      expect(stored.endedAt, endedAt);
      expect(
        (await dataSource.getFinishedSessions()).single.duration,
        const Duration(minutes: 30),
      );
    },
  );

  test(
    'a log for a deleted song keeps the song id and title snapshot',
    () async {
      final plan = PlanDataSourceImp(dataBase: db);
      final deletedPiece = await plan.savePiece(const Piece(title: 'Nocturne'));
      await plan.deletePiece(deletedPiece.id!);
      final session = await dataSource.startSession(DateTime(2026, 11, 14, 18));

      await dataSource.logPiece(
        PieceLog(
          sessionId: session.id,
          songId: deletedPiece.id,
          pieceTitle: deletedPiece.title,
          minutes: 20,
          loggedAt: DateTime(2026, 11, 14, 18, 20),
        ),
      );
      await dataSource.finishSession(
        session.id,
        DateTime(2026, 11, 14, 18, 25),
      );

      expect(await db.select(db.songs).get(), isEmpty);
      final storedLog = (await db.select(db.practiceLogs).get()).single;
      expect(storedLog.songId, deletedPiece.id);
      expect(storedLog.pieceTitle, 'Nocturne');
      expect((await dataSource.getFinishedSessions()).single.pieceCount, 1);
    },
  );

  test('zero-log summaries keep their duration and are newest first', () async {
    final older = await dataSource.startSession(DateTime(2026, 11, 13, 9));
    await dataSource.finishSession(older.id, DateTime(2026, 11, 13, 9, 20));
    final newer = await dataSource.startSession(DateTime(2026, 11, 14, 10));
    await dataSource.finishSession(newer.id, DateTime(2026, 11, 14, 10, 10));

    final summaries = await dataSource.getFinishedSessions();

    expect(summaries.map((summary) => summary.id), [newer.id, older.id]);
    expect(summaries.map((summary) => summary.pieceCount), [0, 0]);
    expect(summaries.map((summary) => summary.loggedMinutes), [0, 0]);
    expect(summaries.map((summary) => summary.duration), [
      const Duration(minutes: 10),
      const Duration(minutes: 20),
    ]);
  });

  group('saved moods', () {
    Future<int> finishedSessionWith(
      List<PieceLog Function(int sessionId)> logs, {
      DateTime? at,
    }) async {
      final startedAt = at ?? DateTime(2026, 11, 18, 9);
      final session = await dataSource.startSession(startedAt);
      for (final build in logs) {
        await dataSource.logPiece(build(session.id));
      }
      await dataSource.finishSession(
        session.id,
        startedAt.add(const Duration(minutes: 45)),
      );
      return session.id;
    }

    PieceLog Function(int) log(
      String title, {
      required DateTime loggedAt,
      PieceMood? mood,
      int minutes = 10,
      int? songId,
    }) =>
        (sessionId) => PieceLog(
          sessionId: sessionId,
          songId: songId,
          pieceTitle: title,
          minutes: minutes,
          mood: mood,
          tempoBpm: 100,
          note: '$title note',
          loggedAt: loggedAt,
        );

    test('details follow logged time, then insertion order for ties, '
        'not insertion order alone', () async {
      final base = DateTime(2026, 11, 18, 9);
      final id = await finishedSessionWith([
        log('Third', loggedAt: base.add(const Duration(minutes: 30))),
        log('First', loggedAt: base.add(const Duration(minutes: 10))),
        log('Second A', loggedAt: base.add(const Duration(minutes: 20))),
        log('Second B', loggedAt: base.add(const Duration(minutes: 20))),
      ]);

      final details = await dataSource.getFinishedSessionDetails(id);

      expect(details!.logs.map((log) => log.pieceTitle), [
        'First',
        'Second A',
        'Second B',
        'Third',
      ]);
    });

    test('missing, zero, negative and discarded session ids have no '
        'details', () async {
      final discarded = await dataSource.startSession(DateTime(2026, 11, 18));
      await dataSource.logPiece(
        log('Gigue', loggedAt: DateTime(2026, 11, 18, 0, 5))(discarded.id),
      );
      await dataSource.discardSession(discarded.id);

      expect(await dataSource.getFinishedSessionDetails(404), isNull);
      expect(await dataSource.getFinishedSessionDetails(0), isNull);
      expect(await dataSource.getFinishedSessionDetails(-1), isNull);
      expect(await dataSource.getFinishedSessionDetails(discarded.id), isNull);
    });

    test(
      'a finished session with no logs has details with an empty list',
      () async {
        final id = await finishedSessionWith([]);

        final details = await dataSource.getFinishedSessionDetails(id);

        expect(details, isNotNull);
        expect(details!.session.id, id);
        expect(details.logs, isEmpty);
      },
    );

    test('an in-progress session has no details and its log mood cannot be '
        'updated through the data source', () async {
      final session = await dataSource.startSession(DateTime(2026, 11, 18, 9));
      await dataSource.logPiece(
        log(
          'Prelude',
          loggedAt: DateTime(2026, 11, 18, 9, 10),
          mood: PieceMood.calm,
        )(session.id),
      );
      final row = (await db.select(db.practiceLogs).get()).single;

      expect(await dataSource.getFinishedSessionDetails(session.id), isNull);
      await expectLater(
        dataSource.updatePieceMood(logId: row.id, mood: PieceMood.proud),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        dataSource.updatePieceMood(logId: row.id, mood: null),
        throwsA(isA<StateError>()),
      );

      final stored = (await db.select(db.practiceLogs).get()).single;
      expect(stored.mood, PieceMood.calm);
    });

    test('a missing or stale (discarded) log id throws and changes '
        'nothing', () async {
      final id = await finishedSessionWith([
        log(
          'Gigue',
          loggedAt: DateTime(2026, 11, 18, 9, 5),
          mood: PieceMood.okay,
        ),
      ]);
      final discarded = await dataSource.startSession(
        DateTime(2026, 11, 18, 11),
      );
      await dataSource.logPiece(
        log('Sarabande', loggedAt: DateTime(2026, 11, 18, 11, 5))(discarded.id),
      );
      final staleId = (await db.select(db.practiceLogs).get())
          .singleWhere((row) => row.sessionId == discarded.id)
          .id;
      await dataSource.discardSession(discarded.id);
      final before = await dataSource.getFinishedSessionDetails(id);

      await expectLater(
        dataSource.updatePieceMood(logId: 9999, mood: PieceMood.proud),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        dataSource.updatePieceMood(logId: staleId, mood: PieceMood.proud),
        throwsA(isA<StateError>()),
      );

      expect(await dataSource.getFinishedSessionDetails(id), before);
      expect(await db.select(db.practiceLogs).get(), hasLength(1));
    });

    test('clearing an already-empty mood succeeds and keeps the log', () async {
      final id = await finishedSessionWith([
        log('Gigue', loggedAt: DateTime(2026, 11, 18, 9, 5)),
      ]);
      final original = (await dataSource.getFinishedSessionDetails(
        id,
      ))!.logs.single;

      final first = await dataSource.updatePieceMood(
        logId: original.id!,
        mood: null,
      );
      final second = await dataSource.updatePieceMood(
        logId: original.id!,
        mood: null,
      );

      expect(first, original);
      expect(second, original);
      expect((await dataSource.getFinishedSessionDetails(id))!.logs, [
        original,
      ]);
    });

    test('clearing never deletes: row count, piece count and logged '
        'minutes stay the same', () async {
      final base = DateTime(2026, 11, 18, 9);
      final id = await finishedSessionWith([
        log(
          'A',
          loggedAt: base.add(const Duration(minutes: 5)),
          mood: PieceMood.proud,
          minutes: 12,
        ),
        log(
          'B',
          loggedAt: base.add(const Duration(minutes: 9)),
          mood: PieceMood.tough,
          minutes: 8,
        ),
      ]);
      final rowsBefore = await db.select(db.practiceLogs).get();
      final summariesBefore = await dataSource.getFinishedSessions();

      for (final row in rowsBefore) {
        await dataSource.updatePieceMood(logId: row.id, mood: null);
      }

      final rowsAfter = await db.select(db.practiceLogs).get();
      expect(rowsAfter, hasLength(rowsBefore.length));
      expect(rowsAfter.map((row) => row.mood), [null, null]);
      expect(rowsAfter.map((row) => row.id), rowsBefore.map((row) => row.id));
      expect(
        rowsAfter.map((row) => row.minutes),
        rowsBefore.map((row) => row.minutes),
      );
      expect(await dataSource.getFinishedSessions(), summariesBefore);
      expect(summariesBefore.single.pieceCount, 2);
      expect(summariesBefore.single.loggedMinutes, 20);
      expect(
        (await dataSource.getFinishedSessionDetails(id))!.logs,
        hasLength(2),
      );
    });

    test('updating the same mood twice is stable and writes one row', () async {
      final id = await finishedSessionWith([
        log(
          'Gigue',
          loggedAt: DateTime(2026, 11, 18, 9, 5),
          mood: PieceMood.calm,
        ),
      ]);
      final original = (await dataSource.getFinishedSessionDetails(
        id,
      ))!.logs.single;

      await dataSource.updatePieceMood(
        logId: original.id!,
        mood: PieceMood.proud,
      );
      final again = await dataSource.updatePieceMood(
        logId: original.id!,
        mood: PieceMood.proud,
      );

      expect(again, original.copyWith(mood: PieceMood.proud));
      expect(await db.select(db.practiceLogs).get(), hasLength(1));
    });

    test('a mood edit on one session leaves other sessions alone', () async {
      final first = await finishedSessionWith([
        log(
          'Gigue',
          loggedAt: DateTime(2026, 11, 17, 9, 5),
          mood: PieceMood.calm,
        ),
      ], at: DateTime(2026, 11, 17, 9));
      final second = await finishedSessionWith([
        log(
          'Gigue',
          loggedAt: DateTime(2026, 11, 18, 9, 5),
          mood: PieceMood.calm,
        ),
      ]);
      final otherBefore = await dataSource.getFinishedSessionDetails(first);
      final target = (await dataSource.getFinishedSessionDetails(
        second,
      ))!.logs.single;

      await dataSource.updatePieceMood(
        logId: target.id!,
        mood: PieceMood.tough,
      );

      expect(await dataSource.getFinishedSessionDetails(first), otherBefore);
      expect(
        (await dataSource.getFinishedSessionDetails(second))!.logs.single.mood,
        PieceMood.tough,
      );
    });

    test('a log whose song was deleted keeps its snapshot and can still '
        'have its mood edited', () async {
      final plan = PlanDataSourceImp(dataBase: db);
      final piece = await plan.savePiece(const Piece(title: 'Nocturne'));
      final id = await finishedSessionWith([
        log(
          'Nocturne',
          loggedAt: DateTime(2026, 11, 18, 9, 5),
          songId: piece.id,
          mood: PieceMood.okay,
        ),
      ]);
      await plan.deletePiece(piece.id!);

      final original = (await dataSource.getFinishedSessionDetails(
        id,
      ))!.logs.single;
      expect(original.songId, piece.id);
      expect(original.pieceTitle, 'Nocturne');

      final updated = await dataSource.updatePieceMood(
        logId: original.id!,
        mood: PieceMood.inspired,
      );

      expect(updated, original.copyWith(mood: PieceMood.inspired));
      expect(
        (await dataSource.getFinishedSessionDetails(id))!.logs.single,
        updated,
      );
    });
  });
}
