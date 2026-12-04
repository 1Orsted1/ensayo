import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/session/session_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/logs_widget_harness.dart';

void main() {
  testWidgets('details show each log in order with its mood icon and name, '
      'or No mood', (tester) async {
    final facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(7, [
        savedLog(1, title: 'Nocturne', mood: PieceMood.inspired),
        savedLog(2, title: 'Etude'),
      ]),
    ]);

    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');

    expect(find.text(en.logs.detailTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('session-detail-header')), findsOneWidget);
    expect(
      tester.getTopLeft(pieceLog(1)).dy,
      lessThan(tester.getTopLeft(pieceLog(2)).dy),
    );
    expect(moodText(tester, 1), en.session.mood.inspired);
    expect(
      find.descendant(
        of: pieceLogMood(1),
        matching: find.byIcon(sessionMoodIcon(PieceMood.inspired)),
      ),
      findsOneWidget,
    );
    expect(moodText(tester, 2), en.logs.noMood);
    expect(pieceLogEdit(1), findsOneWidget);
    expect(pieceLogEdit(2), findsOneWidget);
  });
}
