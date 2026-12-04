import 'package:ensayo/application/logs/session_log_detail_bloc.dart';
import 'package:ensayo/domain/logs/session_log_detail_action_status.dart';
import 'package:ensayo/domain/logs/session_log_detail_load_status.dart';
import 'package:ensayo/domain/session/i_session_facade.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/session_details_fixtures.dart';
import 'session_log_detail_bloc_test.mocks.dart';

@GenerateNiceMocks([MockSpec<ISessionFacade>()])
void main() {
  test('started loads the finished session and moodSaved assigns, changes '
      'and clears only the selected log', () async {
    final facade = MockISessionFacade();
    final calm = savedLog(1, mood: PieceMood.calm, note: 'Rubato');
    final empty = savedLog(2);
    final proud = savedLog(3, mood: PieceMood.proud);
    final details = finishedDetails(7, [calm, empty, proud]);
    when(facade.getFinishedSessionDetails(7)).thenAnswer((_) async => details);
    when(
      facade.updatePieceMood(logId: anyNamed('logId'), mood: anyNamed('mood')),
    ).thenAnswer((invocation) async {
      final id = invocation.namedArguments[#logId] as int;
      final mood = invocation.namedArguments[#mood] as PieceMood?;
      return details.logs
          .singleWhere((log) => log.id == id)
          .copyWith(mood: mood);
    });
    final bloc = SessionLogDetailBloc(facade);
    addTearDown(bloc.close);

    bloc.add(const SessionLogDetailEvent.started(7));
    await pumpEventQueue();

    expect(bloc.state.sessionId, 7);
    expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.loaded);
    expect(bloc.state.details, details);

    bloc.add(
      const SessionLogDetailEvent.moodSaved(logId: 2, mood: PieceMood.inspired),
    );
    await pumpEventQueue();
    bloc.add(
      const SessionLogDetailEvent.moodSaved(logId: 1, mood: PieceMood.proud),
    );
    await pumpEventQueue();
    bloc.add(const SessionLogDetailEvent.moodSaved(logId: 3, mood: null));
    await pumpEventQueue();

    expect(bloc.state.actionStatus, SessionLogDetailActionStatus.idle);
    expect(bloc.state.loadStatus, SessionLogDetailLoadStatus.loaded);
    expect(
      bloc.state.details,
      details.copyWith(
        logs: [
          calm.copyWith(mood: PieceMood.proud),
          empty.copyWith(mood: PieceMood.inspired),
          proud.copyWith(mood: null),
        ],
      ),
    );
    verify(
      facade.updatePieceMood(logId: 2, mood: PieceMood.inspired),
    ).called(1);
    verify(facade.updatePieceMood(logId: 1, mood: PieceMood.proud)).called(1);
    verify(facade.updatePieceMood(logId: 3, mood: null)).called(1);
    verify(facade.getFinishedSessionDetails(7)).called(1);
  });
}
