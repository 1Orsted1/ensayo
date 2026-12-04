import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_summary.dart';
import 'package:ensayo/presentation/logs/session_log_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mockito/mockito.dart';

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

  testWidgets('each finished session shows its local date and start time, '
      'its minutes with a small unit and its piece count, newest first', (
    tester,
  ) async {
    final facade = MockISessionFacade();
    when(facade.getFinishedSessions()).thenAnswer(
      (_) async => [
        SessionSummary(
          id: 2,
          startedAt: DateTime(2026, 11, 15, 7, 30),
          duration: const Duration(minutes: 20),
          pieceCount: 1,
          loggedMinutes: 20,
        ),
        SessionSummary(
          id: 1,
          startedAt: DateTime(2026, 11, 14, 18, 5),
          duration: const Duration(minutes: 42),
          pieceCount: 3,
          loggedMinutes: 40,
        ),
      ],
    );
    await pumpLogsApp(tester, facade);

    final newer = find.byKey(const ValueKey('session-log-2'));
    final older = find.byKey(const ValueKey('session-log-1'));
    final localizations = MaterialLocalizations.of(tester.element(older));
    Finder inOlder(String text) =>
        find.descendant(of: older, matching: find.text(text));

    expect(
      inOlder(localizations.formatMediumDate(DateTime(2026, 11, 14))),
      findsOneWidget,
    );
    expect(
      inOlder(
        localizations.formatTimeOfDay(const TimeOfDay(hour: 18, minute: 5)),
      ),
      findsOneWidget,
    );
    expect(inOlder('42'), findsOneWidget);
    expect(inOlder(en.logs.minutes), findsOneWidget);
    expect(inOlder('3 pieces'), findsOneWidget);
    expect(
      find.descendant(of: newer, matching: find.text('1 piece')),
      findsOneWidget,
    );
    expect(tester.getTopLeft(newer).dy, lessThan(tester.getTopLeft(older).dy));
  });
}
