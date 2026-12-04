import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/logs_widget_harness.dart';

void main() {
  late MockISessionFacade facade;

  setUp(() {
    facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(8, [savedLog(5, sessionId: 8, title: 'Gigue')]),
      finishedDetails(7, [
        savedLog(1, title: 'Nocturne', mood: PieceMood.calm, minutes: 15),
        savedLog(2, title: 'Etude', minutes: 10),
      ]),
    ]);
  });

  testWidgets('each card opens its own session, not the first one', (
    tester,
  ) async {
    await pumpLogsApp(tester, facade);

    await tester.tap(find.byKey(const ValueKey('session-log-7')));
    await tester.pumpAndSettle();

    verify(facade.getFinishedSessionDetails(7)).called(1);
    verifyNever(facade.getFinishedSessionDetails(8));
    expect(find.text('Nocturne'), findsOneWidget);
    expect(find.text('Gigue'), findsNothing);
  });

  testWidgets('a mood edit in details leaves the summary card content '
      'unchanged and does not reload the list', (tester) async {
    await pumpLogsApp(tester, facade);
    final card = find.byKey(const ValueKey('session-log-7'));
    expect(
      find.descendant(of: card, matching: find.text('2 pieces')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('42')),
      findsOneWidget,
    );

    await tester.tap(card);
    await tester.pumpAndSettle();
    await tester.tap(pieceLogEdit(1));
    await tester.pumpAndSettle();
    await tester.tap(moodRemove);
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();
    expect(moodText(tester, 1), en.logs.noMood);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: card, matching: find.text('2 pieces')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('42')),
      findsOneWidget,
    );
    verify(facade.getFinishedSessions()).called(1);
  });

  testWidgets('with no finished sessions the calm empty message shows, not a '
      'blank screen', (tester) async {
    when(facade.getFinishedSessions()).thenAnswer((_) async => []);
    await pumpLogsApp(tester, facade);

    expect(find.text(en.logs.empty), findsOneWidget);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('a free-practice session shows "0 pieces" with its minutes', (
    tester,
  ) async {
    when(facade.getFinishedSessions()).thenAnswer(
      (_) async => [
        SessionSummary(
          id: 3,
          startedAt: DateTime(2026, 11, 18, 9),
          duration: const Duration(minutes: 25),
          pieceCount: 0,
          loggedMinutes: 0,
        ),
      ],
    );
    await pumpLogsApp(tester, facade);
    final card = find.byKey(const ValueKey('session-log-3'));

    expect(
      find.descendant(of: card, matching: find.text('0 pieces')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('25')),
      findsOneWidget,
    );
  });

  testWidgets('a failed load shows the message and a retry, and the retry '
      'loads the list', (tester) async {
    when(facade.getFinishedSessions()).thenThrow(Exception('disk I/O error'));
    await pumpLogsApp(tester, facade);

    expect(find.text(en.logs.loadFailure), findsOneWidget);
    expect(find.text(en.logs.empty), findsNothing);

    stubSessionStorage(facade, [
      finishedDetails(7, [savedLog(1)]),
    ]);
    await tester.tap(find.text(en.logs.retry));
    await tester.pumpAndSettle();

    expect(find.text(en.logs.loadFailure), findsNothing);
    expect(find.byKey(const ValueKey('session-log-7')), findsOneWidget);
  });
}
