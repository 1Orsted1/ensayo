import 'dart:async';

import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/logs_widget_harness.dart';
import '../../helpers/v2_fonts.dart';

void main() {
  late MockISessionFacade facade;
  final calm = savedLog(1, title: 'Nocturne', mood: PieceMood.calm);

  setUp(() {
    facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(7, [calm, savedLog(2, title: 'Etude')]),
    ]);
  });

  Future<void> openEditor(WidgetTester tester, int logId) async {
    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');
    await tester.tap(pieceLogEdit(logId));
    await tester.pumpAndSettle();
    expect(find.byType(PieceMoodForm), findsOneWidget);
  }

  void verifyNoWrites() => verifyNever(
    facade.updatePieceMood(logId: anyNamed('logId'), mood: anyNamed('mood')),
  );

  testWidgets('cancelling after picking Proud writes nothing and keeps '
      'Calm', (tester) async {
    await openEditor(tester, 1);

    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodCancel);
    await tester.pumpAndSettle();

    expect(find.byType(PieceMoodForm), findsNothing);
    expect(moodText(tester, 1), en.session.mood.calm);
    verifyNoWrites();

    // Reopening starts again from the saved value.
    await tester.tap(pieceLogEdit(1));
    await tester.pumpAndSettle();
    expect(chipSelected(tester, 'calm'), isTrue);
    expect(chipSelected(tester, 'proud'), isFalse);
  });

  testWidgets('cancelling after Remove mood writes nothing and keeps Calm', (
    tester,
  ) async {
    await openEditor(tester, 1);

    await tester.tap(moodRemove);
    await tester.pumpAndSettle();
    expect(chipSelected(tester, 'calm'), isFalse);
    // Removing only clears the selection; nothing is written yet.
    verifyNoWrites();
    expect(moodText(tester, 1), en.session.mood.calm);

    await tester.tap(moodCancel);
    await tester.pumpAndSettle();

    expect(moodText(tester, 1), en.session.mood.calm);
    verifyNoWrites();
  });

  testWidgets('dismissing the sheet by tapping outside writes nothing', (
    tester,
  ) async {
    await openEditor(tester, 1);

    await tester.tap(moodChip('tough'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();

    expect(find.byType(PieceMoodForm), findsNothing);
    expect(moodText(tester, 1), en.session.mood.calm);
    verifyNoWrites();
  });

  testWidgets('only one mood can be selected at a time', (tester) async {
    await openEditor(tester, 1);

    await tester.tap(moodChip('tough'));
    await tester.pumpAndSettle();
    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();

    expect(PieceMood.values.where((mood) => chipSelected(tester, mood.name)), [
      PieceMood.proud,
    ]);
    await tester.tap(moodSave);
    await tester.pumpAndSettle();
    verify(facade.updatePieceMood(logId: 1, mood: PieceMood.proud)).called(1);
  });

  testWidgets('a failed save keeps the sheet open with Proud selected and '
      'an inline message, and a retry succeeds', (tester) async {
    var fail = true;
    when(facade.updatePieceMood(logId: 1, mood: anyNamed('mood'))).thenAnswer((
      invocation,
    ) async {
      if (fail) throw Exception('disk I/O error');
      return calm.copyWith(
        mood: invocation.namedArguments[#mood] as PieceMood?,
      );
    });
    await openEditor(tester, 1);

    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    expect(find.byType(PieceMoodForm), findsOneWidget);
    expect(chipSelected(tester, 'proud'), isTrue);
    expect(moodSaveFailure, findsOneWidget);
    expect(find.text(en.logs.moodSaveFailure), findsOneWidget);
    expect(moodText(tester, 1), en.session.mood.calm);

    fail = false;
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    expect(find.byType(PieceMoodForm), findsNothing);
    expect(moodText(tester, 1), en.session.mood.proud);
    verify(facade.updatePieceMood(logId: 1, mood: PieceMood.proud)).called(2);
  });

  testWidgets('a failed save can still be cancelled, leaving Calm', (
    tester,
  ) async {
    when(
      facade.updatePieceMood(logId: 1, mood: anyNamed('mood')),
    ).thenAnswer((_) async => throw Exception('disk I/O error'));
    await openEditor(tester, 1);

    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();
    await tester.tap(moodCancel);
    await tester.pumpAndSettle();

    expect(find.byType(PieceMoodForm), findsNothing);
    expect(moodText(tester, 1), en.session.mood.calm);
  });

  testWidgets('a log that vanished before saving shows the failure, not a '
      'success', (tester) async {
    when(
      facade.updatePieceMood(logId: 1, mood: anyNamed('mood')),
    ).thenAnswer((_) async => throw StateError('log 1 not found'));
    await openEditor(tester, 1);

    await tester.tap(moodChip('inspired'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    expect(find.byType(PieceMoodForm), findsOneWidget);
    expect(moodSaveFailure, findsOneWidget);
    expect(moodText(tester, 1), en.session.mood.calm);
  });

  testWidgets('a double tap on Save performs one save and shows the mood '
      'once', (tester) async {
    final pending = Completer<PieceLog>();
    when(
      facade.updatePieceMood(logId: 1, mood: anyNamed('mood')),
    ).thenAnswer((_) => pending.future);
    await openEditor(tester, 1);

    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pump();
    await tester.tap(moodSave, warnIfMissed: false);
    await tester.pump();

    pending.complete(calm.copyWith(mood: PieceMood.proud));
    await tester.pumpAndSettle();

    verify(facade.updatePieceMood(logId: 1, mood: PieceMood.proud)).called(1);
    expect(find.byType(PieceMoodForm), findsNothing);
    expect(find.text(en.session.mood.proud), findsOneWidget);
  });

  testWidgets('while saving, the editor actions are disabled', (tester) async {
    final pending = Completer<PieceLog>();
    when(
      facade.updatePieceMood(logId: 1, mood: anyNamed('mood')),
    ).thenAnswer((_) => pending.future);
    await openEditor(tester, 1);

    await tester.tap(moodChip('proud'));
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pump();

    expect(tester.widget<ButtonStyleButton>(moodSave).enabled, isFalse);
    expect(tester.widget<ButtonStyleButton>(moodCancel).enabled, isFalse);
    expect(tester.widget<ButtonStyleButton>(moodRemove).enabled, isFalse);

    pending.complete(calm.copyWith(mood: PieceMood.proud));
    await tester.pumpAndSettle();
  });

  testWidgets('Remove mood then Save sends a null mood, and the log stays', (
    tester,
  ) async {
    await openEditor(tester, 1);

    await tester.tap(moodRemove);
    await tester.pumpAndSettle();
    await tester.tap(moodSave);
    await tester.pumpAndSettle();

    verify(facade.updatePieceMood(logId: 1, mood: null)).called(1);
    expect(pieceLog(1), findsOneWidget);
    expect(find.text('Nocturne'), findsOneWidget);
    expect(moodText(tester, 1), en.logs.noMood);
  });

  testWidgets('an empty log offers no Remove mood until a mood is picked', (
    tester,
  ) async {
    await openEditor(tester, 2);

    expect(tester.widget<ButtonStyleButton>(moodRemove).enabled, isFalse);
    await tester.tap(moodChip('okay'));
    await tester.pumpAndSettle();
    expect(tester.widget<ButtonStyleButton>(moodRemove).enabled, isTrue);
  });

  group('with the bundled fonts', () {
    setUpAll(loadV2Fonts);

    testWidgets('in Spanish at 320 pt with large text the shared picker and '
        'actions fit, and choosing Orgulloso saves it', (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final es = AppLocale.es.buildSync();

      await pumpLogsApp(
        tester,
        facade,
        initialLocation: '/logs/7',
        physicalSize: const Size(320 * 3, 2532),
      );
      await tester.tap(pieceLogEdit(1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final mood in PieceMood.values) {
        expect(moodChip(mood.name).hitTestable(), findsOneWidget);
      }
      expect(find.text(es.session.mood.proud), findsOneWidget);
      for (final element
          in find
              .descendant(
                of: find.byType(PieceMoodForm),
                matching: find.byType(RichText),
              )
              .evaluate()) {
        final p = element.renderObject! as RenderParagraph;
        final text = p.text.toPlainText();
        expect(p.didExceedMaxLines, isFalse, reason: text);
        final rect = p.localToGlobal(Offset.zero) & p.size;
        expect(rect.left, greaterThanOrEqualTo(-0.5), reason: text);
        expect(rect.right, lessThanOrEqualTo(320.5), reason: text);
      }
      for (final action in [moodSave, moodCancel, moodRemove]) {
        expect(action.hitTestable(), findsOneWidget, reason: '$action');
      }

      await tester.tap(moodChip('proud'));
      await tester.pumpAndSettle();
      await tester.tap(moodSave);
      await tester.pumpAndSettle();
      verify(facade.updatePieceMood(logId: 1, mood: PieceMood.proud)).called(1);
      expect(find.byType(PieceMoodForm), findsNothing);
      expect(moodText(tester, 1), es.session.mood.proud);
    });
  });
}
