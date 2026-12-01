import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/logs_widget_harness.dart';

void main() {
  testWidgets('a Logs card opens its details, Back returns to the same '
      'list, and reopening shows the saved mood', (tester) async {
    final facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(8, [savedLog(5, sessionId: 8)]),
      finishedDetails(7, [savedLog(1, mood: PieceMood.calm), savedLog(2)]),
    ]);
    final app = await pumpLogsApp(tester, facade);
    final card = find.byKey(const ValueKey('session-log-7'));
    final otherCard = find.byKey(const ValueKey('session-log-8'));

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(currentPath(app.router), '/logs/7');
    expect(find.byType(SessionLogDetailScreen), findsOneWidget);

    await tester.tap(pieceLogEdit(2));
    await tester.pumpAndSettle();
    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(currentPath(app.router), '/logs');
    expect(find.byType(LogsScreen), findsOneWidget);
    expect(find.byType(SessionLogDetailScreen), findsNothing);
    expect(card, findsOneWidget);
    expect(otherCard, findsOneWidget);

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(moodText(tester, 1), en.session.mood.calm);
    expect(moodText(tester, 2), en.session.mood.proud);
  });
}
