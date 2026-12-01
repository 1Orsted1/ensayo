import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/logs_widget_harness.dart';

void main() {
  testWidgets('tapping a finished session card opens its details with the '
      'logs in logging order', (tester) async {
    final facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(7, [
        savedLog(1, title: 'Nocturne', mood: PieceMood.calm),
        savedLog(2, title: 'Etude'),
      ]),
    ]);
    final app = await pumpLogsApp(tester, facade);

    await tester.tap(find.byKey(const ValueKey('session-log-7')));
    await tester.pumpAndSettle();

    expect(find.byType(SessionLogDetailScreen), findsOneWidget);
    expect(currentPath(app.router), '/logs/7');
    expect(find.byKey(const ValueKey('session-detail-header')), findsOneWidget);
    expect(
      tester.getTopLeft(pieceLog(1)).dy,
      lessThan(tester.getTopLeft(pieceLog(2)).dy),
    );
    expect(find.text('Nocturne'), findsOneWidget);
    expect(find.text('Etude'), findsOneWidget);
  });
}
