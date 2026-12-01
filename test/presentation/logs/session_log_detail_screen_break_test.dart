import 'dart:async';

import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/session/session_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/logs_widget_harness.dart';

void main() {
  late MockISessionFacade facade;

  setUp(() => facade = MockISessionFacade());

  testWidgets('a session with no pieces shows a calm message and no '
      'editor', (tester) async {
    stubSessionStorage(facade, [finishedDetails(7, [])]);

    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');

    expect(find.byKey(const ValueKey('session-detail-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('session-detail-empty')), findsOneWidget);
    expect(find.text(en.logs.detailEmpty), findsOneWidget);
    expect(anyEditButton, findsNothing);
    expect(find.text(en.logs.editMood), findsNothing);
  });

  testWidgets('a missing session shows unavailable with no editor, and Back '
      'returns to Logs', (tester) async {
    stubSessionStorage(facade, [
      finishedDetails(7, [savedLog(1)]),
    ]);

    final app = await pumpLogsApp(tester, facade, initialLocation: '/logs/404');

    expect(
      find.byKey(const ValueKey('session-detail-unavailable')),
      findsOneWidget,
    );
    expect(find.text(en.logs.detailUnavailable), findsOneWidget);
    expect(anyEditButton, findsNothing);

    await tester.tap(find.byKey(const ValueKey('session-detail-back')));
    await tester.pumpAndSettle();

    expect(currentPath(app.router), '/logs');
    expect(find.byType(LogsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('session-log-7')), findsOneWidget);
  });

  testWidgets('a load failure shows a retry instead of an empty page, and '
      'retry loads the details', (tester) async {
    stubSessionStorage(facade, [
      finishedDetails(7, [savedLog(1)]),
    ]);
    var fail = true;
    when(facade.getFinishedSessionDetails(7)).thenAnswer((_) async {
      if (fail) throw Exception('disk I/O error');
      return finishedDetails(7, [savedLog(1, mood: PieceMood.calm)]);
    });

    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');

    expect(
      find.byKey(const ValueKey('session-detail-load-failure')),
      findsOneWidget,
    );
    expect(find.text(en.logs.detailLoadFailure), findsOneWidget);
    expect(find.byKey(const ValueKey('session-detail-empty')), findsNothing);
    expect(anyEditButton, findsNothing);

    fail = false;
    await tester.tap(find.text(en.logs.retry));
    await tester.pumpAndSettle();

    expect(moodText(tester, 1), en.session.mood.calm);
    verify(facade.getFinishedSessionDetails(7)).called(2);
  });

  testWidgets('while details are loading no editor is offered', (tester) async {
    final pending = Completer<SessionDetails?>();
    stubSessionStorage(facade, []);
    when(facade.getFinishedSessionDetails(7)).thenAnswer((_) => pending.future);

    await pumpLogsApp(
      tester,
      facade,
      initialLocation: '/logs/7',
      settle: false,
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(anyEditButton, findsNothing);

    pending.complete(finishedDetails(7, [savedLog(1)]));
    await tester.pumpAndSettle();
    expect(pieceLogEdit(1), findsOneWidget);
  });

  testWidgets('every mood shows its own icon and name', (tester) async {
    stubSessionStorage(facade, [
      finishedDetails(7, [
        for (final (i, mood) in PieceMood.values.indexed)
          savedLog(i + 1, mood: mood),
      ]),
    ]);

    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');

    for (final (i, mood) in PieceMood.values.indexed) {
      await tester.ensureVisible(pieceLogMood(i + 1));
      expect(moodText(tester, i + 1), sessionMoodLabel(en, mood));
      expect(
        find.descendant(
          of: pieceLogMood(i + 1),
          matching: find.byIcon(sessionMoodIcon(mood)),
        ),
        findsOneWidget,
      );
    }
  });

  Future<Translations> useSpanish(WidgetTester tester) async {
    // Spanish strings are a deferred library, so load them for real.
    final es = (await tester.runAsync(() => AppLocale.es.build()))!;
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
    addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
    stubSessionStorage(facade, [
      finishedDetails(7, [savedLog(1, mood: PieceMood.inspired), savedLog(2)]),
    ]);
    return es;
  }

  testWidgets('in Spanish moods and No mood are translated', (tester) async {
    final es = await useSpanish(tester);

    // Wider than the design width so the labels can be checked apart from
    // the Spanish overflow below.
    await pumpLogsApp(
      tester,
      facade,
      initialLocation: '/logs/7',
      physicalSize: const Size(2048, 2732),
    );

    expect(find.text(es.logs.detailTitle), findsOneWidget);
    expect(moodText(tester, 1), es.session.mood.inspired);
    expect(moodText(tester, 2), es.logs.noMood);
    expect(find.text(en.logs.noMood), findsNothing);
    expect(find.text(en.session.mood.inspired), findsNothing);
  });

  testWidgets('in Spanish a log tile fits the 390 pt design width', (
    tester,
  ) async {
    await useSpanish(tester);

    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');

    expect(tester.takeException(), isNull);
    expect(moodText(tester, 2), isNotEmpty);
  });
}
