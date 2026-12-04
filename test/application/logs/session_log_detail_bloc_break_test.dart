import 'dart:async';

import 'package:ensayo/application/logs/session_log_detail_bloc.dart';
import 'package:ensayo/domain/logs/session_log_detail_action_status.dart';
import 'package:ensayo/domain/logs/session_log_detail_load_status.dart';
import 'package:ensayo/domain/session/i_session_facade.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/recording_bloc_observer.dart';
import '../../helpers/session_details_fixtures.dart';
import 'session_log_detail_bloc_break_test.mocks.dart';

@GenerateNiceMocks([MockSpec<ISessionFacade>()])
void main() {
  late MockISessionFacade facade;
  late SessionLogDetailBloc bloc;
  late RecordingBlocObserver observer;
  final storageError = Exception('disk I/O error');
  final calm = savedLog(1, mood: PieceMood.calm, note: 'Rubato');
  final empty = savedLog(2);
  final details = finishedDetails(7, [calm, empty]);

  setUp(() {
    observer = RecordingBlocObserver.install(addTearDown);
    facade = MockISessionFacade();
    bloc = SessionLogDetailBloc(facade);
  });

  tearDown(() => bloc.close());

  Future<void> send(SessionLogDetailEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> loadDetails() async {
    when(facade.getFinishedSessionDetails(7)).thenAnswer((_) async => details);
    await send(const SessionLogDetailEvent.started(7));
    expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.loaded);
  }

  void answerSave(Future<PieceLog> Function() answer) => when(
    facade.updatePieceMood(logId: anyNamed('logId'), mood: anyNamed('mood')),
  ).thenAnswer((_) => answer());

  group('SessionLogDetailBloc adversarial cases', () {
    test('a missing, discarded or unfinished session is notFound, not a '
        'failure', () async {
      when(facade.getFinishedSessionDetails(404)).thenAnswer((_) async => null);

      await send(const SessionLogDetailEvent.started(404));

      expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.notFound);
      expect(bloc.state.details, isNull);
      expect(bloc.state.sessionId, 404);
      expect(observer.errors, isEmpty);
    });

    test('a failed load reports failure via addError and a retry '
        'succeeds', () async {
      when(
        facade.getFinishedSessionDetails(7),
      ).thenAnswer((_) async => throw storageError);

      await send(const SessionLogDetailEvent.started(7));

      expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.failure);
      expect(bloc.state.sessionId, 7);
      expect(bloc.state.details, isNull);
      expect(observer.errors, [storageError]);

      when(
        facade.getFinishedSessionDetails(7),
      ).thenAnswer((_) async => details);
      await send(const SessionLogDetailEvent.started(7));

      expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.loaded);
      expect(bloc.state.details, details);
      verify(facade.getFinishedSessionDetails(7)).called(2);
    });

    test('a save before details are loaded is ignored', () async {
      await send(
        const SessionLogDetailEvent.moodSaved(logId: 1, mood: PieceMood.proud),
      );

      verifyNever(
        facade.updatePieceMood(
          logId: anyNamed('logId'),
          mood: anyNamed('mood'),
        ),
      );
      expect(bloc.state.actionStatus, SessionLogDetailActionStatus.idle);
    });

    test('a save after notFound is ignored', () async {
      when(facade.getFinishedSessionDetails(7)).thenAnswer((_) async => null);
      await send(const SessionLogDetailEvent.started(7));

      await send(
        const SessionLogDetailEvent.moodSaved(logId: 1, mood: PieceMood.proud),
      );

      verifyNever(
        facade.updatePieceMood(
          logId: anyNamed('logId'),
          mood: anyNamed('mood'),
        ),
      );
      expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.notFound);
    });

    test('a save for a log id not in these details is ignored', () async {
      await loadDetails();

      await send(
        const SessionLogDetailEvent.moodSaved(
          logId: 999,
          mood: PieceMood.proud,
        ),
      );

      verifyNever(
        facade.updatePieceMood(
          logId: anyNamed('logId'),
          mood: anyNamed('mood'),
        ),
      );
      expect(bloc.state.details, details);
      expect(bloc.state.actionStatus, SessionLogDetailActionStatus.idle);
    });

    test(
      'a double save calls the facade once and shows the mood once',
      () async {
        await loadDetails();
        final pending = Completer<PieceLog>();
        answerSave(() => pending.future);

        bloc
          ..add(
            const SessionLogDetailEvent.moodSaved(
              logId: 1,
              mood: PieceMood.proud,
            ),
          )
          ..add(
            const SessionLogDetailEvent.moodSaved(
              logId: 1,
              mood: PieceMood.proud,
            ),
          );
        await pumpEventQueue();
        expect(
          bloc.state.actionStatus,
          SessionLogDetailActionStatus.inProgress,
        );

        pending.complete(calm.copyWith(mood: PieceMood.proud));
        await pumpEventQueue();

        verify(
          facade.updatePieceMood(logId: 1, mood: PieceMood.proud),
        ).called(1);
        expect(bloc.state.actionStatus, SessionLogDetailActionStatus.idle);
        expect(bloc.state.details!.logs, [
          calm.copyWith(mood: PieceMood.proud),
          empty,
        ]);
      },
    );

    test(
      'a save for another log while one is in progress is ignored',
      () async {
        await loadDetails();
        final pending = Completer<PieceLog>();
        answerSave(() => pending.future);

        bloc
          ..add(
            const SessionLogDetailEvent.moodSaved(
              logId: 1,
              mood: PieceMood.proud,
            ),
          )
          ..add(
            const SessionLogDetailEvent.moodSaved(
              logId: 2,
              mood: PieceMood.tough,
            ),
          );
        await pumpEventQueue();
        pending.complete(calm.copyWith(mood: PieceMood.proud));
        await pumpEventQueue();

        verifyNever(facade.updatePieceMood(logId: 2, mood: anyNamed('mood')));
        expect(bloc.state.details!.logs[1], empty);
      },
    );

    test('a repeated started while loading cannot replace the first '
        'response', () async {
      final first = Completer<SessionDetails?>();
      when(facade.getFinishedSessionDetails(7)).thenAnswer((_) => first.future);
      when(
        facade.getFinishedSessionDetails(8),
      ).thenAnswer((_) async => finishedDetails(8, [savedLog(5)]));

      bloc
        ..add(const SessionLogDetailEvent.started(7))
        ..add(const SessionLogDetailEvent.started(8));
      await pumpEventQueue();
      first.complete(details);
      await pumpEventQueue();

      expect(bloc.state.sessionId, 7);
      expect(bloc.state.details, details);
      verifyNever(facade.getFinishedSessionDetails(8));
    });

    test('a started while saving is ignored so the save result is not '
        'replaced by a reload', () async {
      await loadDetails();
      final pending = Completer<PieceLog>();
      answerSave(() => pending.future);

      bloc
        ..add(
          const SessionLogDetailEvent.moodSaved(
            logId: 2,
            mood: PieceMood.inspired,
          ),
        )
        ..add(const SessionLogDetailEvent.started(7));
      await pumpEventQueue();
      pending.complete(empty.copyWith(mood: PieceMood.inspired));
      await pumpEventQueue();

      verify(facade.getFinishedSessionDetails(7)).called(1);
      expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.loaded);
      expect(bloc.state.details!.logs[1].mood, PieceMood.inspired);
    });

    test('a failed save keeps the old details, reports the error and a '
        'retry succeeds', () async {
      await loadDetails();
      answerSave(() async => throw storageError);

      await send(
        const SessionLogDetailEvent.moodSaved(logId: 1, mood: PieceMood.proud),
      );

      expect(bloc.state.actionStatus, SessionLogDetailActionStatus.failure);
      expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.loaded);
      expect(bloc.state.details, details);
      expect(observer.errors, [storageError]);

      answerSave(() async => calm.copyWith(mood: PieceMood.proud));
      await send(
        const SessionLogDetailEvent.moodSaved(logId: 1, mood: PieceMood.proud),
      );

      expect(bloc.state.actionStatus, SessionLogDetailActionStatus.idle);
      expect(bloc.state.details!.logs.first.mood, PieceMood.proud);
      verify(facade.updatePieceMood(logId: 1, mood: PieceMood.proud)).called(2);
    });

    test('a log that vanished before saving (StateError) is a failure, not '
        'a success', () async {
      await loadDetails();
      answerSave(() async => throw StateError('log 1 not found'));

      await send(const SessionLogDetailEvent.moodSaved(logId: 1, mood: null));

      expect(bloc.state.actionStatus, SessionLogDetailActionStatus.failure);
      expect(bloc.state.details, details);
    });

    test('the shown log is the persisted row the facade returns', () async {
      await loadDetails();
      final persisted = calm.copyWith(mood: PieceMood.okay);
      answerSave(() async => persisted);

      await send(
        const SessionLogDetailEvent.moodSaved(logId: 1, mood: PieceMood.okay),
      );

      expect(bloc.state.details!.logs, [persisted, empty]);
    });
  });
}
