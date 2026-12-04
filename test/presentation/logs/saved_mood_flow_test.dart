import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/infra/app_database.dart';
import 'package:ensayo/infra/session/session_data_source_imp.dart';
import 'package:ensayo/infra/session/session_facade_imp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/logs_widget_harness.dart';

/// Offline lifecycle over the real data source, facade and blocs on an
/// on-disk database, closed and reopened to stand in for an app restart.
/// (Stands in for the device-only `integration_test` flow.)
void main() {
  late Directory dir;
  late File file;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    dir = Directory.systemTemp.createTempSync('ensayo_saved_mood_');
    file = File('${dir.path}/app.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  testWidgets('create, finish, read, assign, change and clear moods, then '
      'restart and find the same values', (tester) async {
    var db = AppDatabase(NativeDatabase(file));
    var facade = SessionFacadeImp(
      sessionDataSource: SessionDataSourceImp(dataBase: db),
    );
    final startedAt = DateTime(2026, 11, 18, 18);
    final moods = <PieceMood?>[...PieceMood.values, null];

    final sessionId = (await tester.runAsync(() async {
      final session = await facade.startSession(startedAt);
      for (final (i, mood) in moods.indexed) {
        await facade.logPiece(
          PieceLog(
            sessionId: session.id,
            pieceTitle: 'Piece $i',
            minutes: 5 + i,
            mood: mood,
            tempoBpm: 80 + i,
            note: 'note $i',
            loggedAt: startedAt.add(Duration(minutes: 5 * (i + 1))),
          ),
        );
      }
      await facade.finishSession(
        session.id,
        startedAt.add(const Duration(minutes: 40)),
      );
      return session.id;
    }))!;
    final before = (await tester.runAsync(
      () => facade.getFinishedSessionDetails(sessionId),
    ))!;
    final summariesBefore = (await tester.runAsync(
      facade.getFinishedSessions,
    ))!;
    final ids = [for (final log in before.logs) log.id!];

    // Real Drift futures complete outside fake time, so let them run.
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();
      }
    }

    // Tall enough to build every log tile; layout is covered elsewhere.
    const tall = Size(1170, 7200);
    await pumpLogsApp(tester, facade, settle: false, physicalSize: tall);
    await settle();
    await tester.tap(find.byKey(ValueKey('session-log-$sessionId')));
    await settle();

    // Read: every saved value is shown.
    for (final (i, mood) in moods.indexed) {
      await tester.ensureVisible(pieceLogMood(ids[i]));
      expect(
        moodText(tester, ids[i]),
        mood == null ? en.logs.noMood : moodLabel(mood),
      );
    }

    Future<void> saveMood(int logId, Finder choice) async {
      await tester.ensureVisible(pieceLogEdit(logId));
      await tester.pumpAndSettle();
      await tester.tap(pieceLogEdit(logId));
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.pumpAndSettle();
      await tester.tap(moodSave);
      await settle();
    }

    await saveMood(ids[5], moodChip('inspired')); // assign
    await saveMood(ids[2], moodChip('proud')); // change Calm -> Proud
    await saveMood(ids[4], moodRemove); // clear Proud

    expect(moodText(tester, ids[5]), en.session.mood.inspired);
    expect(moodText(tester, ids[2]), en.session.mood.proud);
    expect(moodText(tester, ids[4]), en.logs.noMood);

    // Restart: drop the UI and the database, then reopen the same file.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
    db = AppDatabase(NativeDatabase(file));
    addTearDown(() => tester.runAsync(db.close));
    facade = SessionFacadeImp(
      sessionDataSource: SessionDataSourceImp(dataBase: db),
    );

    final after = (await tester.runAsync(
      () => facade.getFinishedSessionDetails(sessionId),
    ))!;
    final expectedMoods = [...moods]
      ..[5] = PieceMood.inspired
      ..[2] = PieceMood.proud
      ..[4] = null;
    expect(after.logs.map((log) => log.mood), expectedMoods);
    expect(after.logs, [
      for (final (i, log) in before.logs.indexed)
        log.copyWith(mood: expectedMoods[i]),
    ]);
    expect(await tester.runAsync(facade.getFinishedSessions), summariesBefore);
    final version = (await tester.runAsync(
      () => db.customSelect('PRAGMA user_version').getSingle(),
    ))!;
    expect(version.read<int>('user_version'), 3);
    expect(db.schemaVersion, 3);

    // The reopened app shows the persisted values.
    await pumpLogsApp(
      tester,
      facade,
      initialLocation: '/logs/$sessionId',
      settle: false,
      physicalSize: tall,
    );
    await settle();
    await tester.ensureVisible(pieceLogMood(ids[5]));
    expect(moodText(tester, ids[5]), en.session.mood.inspired);
    expect(moodText(tester, ids[2]), en.session.mood.proud);
    expect(moodText(tester, ids[4]), en.logs.noMood);
  });
}

String moodLabel(PieceMood mood) => switch (mood) {
  PieceMood.tough => en.session.mood.tough,
  PieceMood.okay => en.session.mood.okay,
  PieceMood.calm => en.session.mood.calm,
  PieceMood.inspired => en.session.mood.inspired,
  PieceMood.proud => en.session.mood.proud,
};
