import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/logs_widget_harness.dart';

void main() {
  late MockISessionFacade facade;

  setUp(() {
    facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(5, [savedLog(1, sessionId: 5)]),
    ]);
  });

  for (final malformed in ['abc', '0', '-1', '+5', '5.0', '5abc', '%20']) {
    testWidgets('/logs/$malformed returns to the Logs list with no editor', (
      tester,
    ) async {
      final app = await pumpLogsApp(
        tester,
        facade,
        initialLocation: '/logs/$malformed',
      );

      expect(currentPath(app.router), '/logs');
      expect(find.byType(LogsScreen), findsOneWidget);
      expect(find.byType(SessionLogDetailScreen), findsNothing);
      expect(find.byType(PieceMoodForm), findsNothing);
      expect(anyEditButton, findsNothing);
      verifyNever(facade.getFinishedSessionDetails(any));
    });
  }

  testWidgets('navigating to a malformed id from inside the app also lands '
      'on the list', (tester) async {
    final app = await pumpLogsApp(tester, facade);

    app.router.go('/logs/abc');
    await tester.pumpAndSettle();

    expect(currentPath(app.router), '/logs');
    expect(find.byType(SessionLogDetailScreen), findsNothing);
  });

  testWidgets('a deep link to a missing or unfinished session shows '
      'unavailable, and Back lands on the Logs list', (tester) async {
    // The facade reports null for missing, discarded and in-progress ids.
    final app = await pumpLogsApp(tester, facade, initialLocation: '/logs/99');

    expect(
      find.byKey(const ValueKey('session-detail-unavailable')),
      findsOneWidget,
    );
    expect(anyEditButton, findsNothing);
    verify(facade.getFinishedSessionDetails(99)).called(1);

    await tester.tap(find.byKey(const ValueKey('session-detail-back')));
    await tester.pumpAndSettle();

    expect(currentPath(app.router), '/logs');
    expect(find.byType(LogsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('session-log-5')), findsOneWidget);
  });

  testWidgets('opening one session, going back and opening it again starts '
      'a fresh load each time', (tester) async {
    await pumpLogsApp(tester, facade);
    final card = find.byKey(const ValueKey('session-log-5'));

    for (var i = 0; i < 2; i++) {
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(pieceLog(1), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    verify(facade.getFinishedSessionDetails(5)).called(2);
    expect(find.byType(LogsScreen), findsOneWidget);
  });
}
