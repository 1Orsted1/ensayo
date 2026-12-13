import 'dart:async';

import 'package:ensayo/application/plan/plan_bloc.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/application/theme/theme_cubit.dart';
import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/painted_chip.dart';
import '../../helpers/v2_fonts.dart';

const _nocturne = Piece(id: 1, title: 'Nocturne', targetBpm: 72);
const _etude = Piece(id: 3, title: 'Etude');
const _gigue = Piece(id: 4, title: 'Gigue', targetBpm: 96);

final _tempoError = en.session.validation.tempoOutOfRange(min: 1, max: 300);
final _noteError = en.session.validation.noteTooLong(max: 500);

void main() {
  late MockISessionFacade session;
  late MockIPlanFacade plan;
  late MockIMetricsFacade metrics;

  setUp(() {
    session = MockISessionFacade();
    plan = MockIPlanFacade();
    metrics = MockIMetricsFacade();
    stubSessionStorage(session);
    stubPlan(plan, [_nocturne, _etude, _gigue]);
    stubMetrics(metrics);
  });

  Future<void> startSession(WidgetTester tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);
  }

  bool selected(WidgetTester tester, String mood) =>
      tester.widget<ChoiceChip>(moodChip(mood)).selected;

  for (final tempo in ['0', '301']) {
    testWidgets('a typed tempo of $tempo shows the 1–300 BPM range and '
        'saves nothing', (tester) async {
      await startSession(tester);

      await tester.enterText(tempoField, tempo);
      await tapVisible(tester, logButton);

      expect(find.text(_tempoError), findsOneWidget);
      verifyNever(session.logPiece(any));
      expect(find.text('PIECE 1 OF 3'), findsOneWidget);
    });
  }

  testWidgets('the tempo stepper stays at 300 on + and at 1 on −', (
    tester,
  ) async {
    await startSession(tester);

    await tester.enterText(tempoField, '300');
    await tapVisible(tester, tempoIncrease);
    expect(fieldText(tester, tempoField), '300');

    await tester.enterText(tempoField, '1');
    await tapVisible(tester, tempoDecrease);
    expect(fieldText(tester, tempoField), '1');
  });

  testWidgets('a 501-character note shows the limit and saves nothing, '
      'while 500 characters save', (tester) async {
    await startSession(tester);

    await tester.enterText(noteField, 'a' * 501);
    await tapVisible(tester, logButton);
    expect(find.text(_noteError), findsOneWidget);
    verifyNever(session.logPiece(any));

    await tester.enterText(noteField, 'a' * 500);
    await tapVisible(tester, logButton);
    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.note, 'a' * 500);
  });

  testWidgets('Calm, then Proud, then Proud again leaves no mood, and the '
      'log is saved without one', (tester) async {
    await startSession(tester);

    await tapVisible(tester, moodChip('calm'));
    await tapVisible(tester, moodChip('proud'));
    expect(selected(tester, 'calm'), isFalse);
    expect(selected(tester, 'proud'), isTrue);
    await tapVisible(tester, moodChip('proud'));
    for (final mood in PieceMood.values) {
      expect(selected(tester, mood.name), isFalse, reason: mood.name);
    }

    await tapVisible(tester, logButton);
    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.mood, isNull);
  });

  testWidgets('Skip moves to the next piece without saving or counting it', (
    tester,
  ) async {
    await startSession(tester);
    expect(find.text('PIECE 1 OF 3'), findsOneWidget);

    await tapVisible(tester, skipButton);

    expect(find.text('PIECE 2 OF 3'), findsOneWidget);
    expect(find.text('Etude'), findsOneWidget);
    verifyNever(session.logPiece(any));
    await scrollTo(tester, find.text('0 pieces completed'));
    expect(find.text('0 pieces completed'), findsOneWidget);
  });

  testWidgets('a piece with no target tempo starts with an empty, optional '
      'tempo', (tester) async {
    stubPlan(plan, [_etude, _nocturne]);
    await startSession(tester);
    expect(find.text('Etude'), findsOneWidget);
    expect(fieldText(tester, tempoField), isEmpty);

    await tapVisible(tester, logButton);

    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.tempoBpm, isNull);
    expect(find.text(_tempoError), findsNothing);
  });

  // F.2: after a log or skip the fields stay bound to the disposed form.
  testWidgets(
    'after a log, the next piece starts with no mood, an empty note and its '
    'own tempo, and what the user enters for it is saved',
    (tester) async {
      await startSession(tester);
      await tapVisible(tester, moodChip('calm'));
      await tester.enterText(noteField, 'First piece');
      await tapVisible(tester, logButton);

      expect(find.text('PIECE 2 OF 3'), findsOneWidget);
      expect(selected(tester, 'calm'), isFalse);
      expect(fieldText(tester, noteField), isEmpty);
      expect(fieldText(tester, tempoField), isEmpty);

      await tapVisible(tester, moodChip('proud'));
      await tester.enterText(noteField, 'Second piece');
      await tester.enterText(tempoField, '100');
      await tapVisible(tester, logButton);

      final logs = verify(
        session.logPiece(captureAny),
      ).captured.cast<PieceLog>();
      expect(logs.last.pieceTitle, 'Etude');
      expect(logs.last.mood, PieceMood.proud);
      expect(logs.last.note, 'Second piece');
      expect(logs.last.tempoBpm, 100);
      expect(tester.takeException(), isNull);
    },
  );

  // F.2: skipping also leaves the previous piece's values on screen.
  testWidgets('after Skip, the next piece shows its own target tempo', (
    tester,
  ) async {
    await startSession(tester);
    await tapVisible(tester, skipButton);
    await tapVisible(tester, skipButton);

    expect(find.text('Gigue'), findsOneWidget);
    expect(fieldText(tester, tempoField), '96');
  });

  testWidgets('a piece logged 20 seconds after the previous one is '
      'prefilled with 1 minute', (tester) async {
    await startSession(tester);
    await tester.pump(const Duration(minutes: 5));
    await tapVisible(tester, logButton);

    await tester.pump(const Duration(seconds: 20));
    await scrollTo(tester, durationValue);
    expect(textOf(tester, durationValue), '1 ${en.session.minutesUnit}');
    await tapVisible(tester, logButton);

    final logs = verify(session.logPiece(captureAny)).captured.cast<PieceLog>();
    expect(logs.map((log) => log.minutes), [5, 1]);
  });

  testWidgets('a failed save shows a calm message, keeps the same piece and '
      'keeps mood, note and tempo', (tester) async {
    await startSession(tester);
    when(session.logPiece(any)).thenThrow(Exception('disk I/O error'));

    await tapVisible(tester, moodChip('tough'));
    await tester.enterText(noteField, 'Left hand rushed');
    await tester.enterText(tempoField, '88');
    await tapVisible(tester, logButton);

    expect(find.text(en.session.failure.log), findsOneWidget);
    expect(find.text('PIECE 1 OF 3'), findsOneWidget);
    expect(selected(tester, 'tough'), isTrue);
    expect(fieldText(tester, noteField), 'Left hand rushed');
    expect(fieldText(tester, tempoField), '88');

    // Storage recovers: the retry saves the kept input.
    when(session.logPiece(any)).thenAnswer((_) async {});
    await tapVisible(tester, logButton);
    final log = verify(session.logPiece(captureAny)).captured.last as PieceLog;
    expect(log.mood, PieceMood.tough);
    expect(log.note, 'Left hand rushed');
    expect(log.tempoBpm, 88);
    expect(find.text('PIECE 2 OF 3'), findsOneWidget);
  });

  testWidgets('a double tap on Log Piece & Continue saves one log', (
    tester,
  ) async {
    await startSession(tester);
    final pending = Completer<void>();
    when(session.logPiece(any)).thenAnswer((_) => pending.future);

    await tester.ensureVisible(logButton);
    await tester.pumpAndSettle();
    await tester.tap(logButton);
    await tester.tap(logButton);
    await tester.pump();
    pending.complete();
    await tester.pumpAndSettle();

    verify(session.logPiece(any)).called(1);
    expect(find.text('PIECE 2 OF 3'), findsOneWidget);
  });

  testWidgets('adding a piece to the plan mid-session does not change the '
      'queue or its count', (tester) async {
    await startSession(tester);
    stubPlan(plan, [_nocturne, _etude, _gigue, const Piece(id: 9, title: 'X')]);

    getIt<PlanBloc>().add(const PlanEvent.started());
    await tester.pumpAndSettle();

    expect(find.text('PIECE 1 OF 3'), findsOneWidget);
  });

  // F.1: moving the slider never marks the control dirty, so the auto
  // value keeps overriding the user's choice.
  testWidgets('a duration the user sets on the slider is shown and saved', (
    tester,
  ) async {
    await startSession(tester);
    await tester.pump(const Duration(minutes: 3));
    await scrollTo(tester, durationSlider);

    // The same callback a drag fires.
    tester.widget<Slider>(durationSlider).onChanged!(15);
    await tester.pumpAndSettle();
    expect(textOf(tester, durationValue), '15 ${en.session.minutesUnit}');

    await tapVisible(tester, logButton);
    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.minutes, 15);
  });

  testWidgets('a typed tempo steps from the typed value: 120 then + reads '
      '121, − twice reads 119, and 119 is saved', (tester) async {
    await startSession(tester);

    await tester.enterText(tempoField, '120');
    await tapVisible(tester, tempoIncrease);
    expect(fieldText(tester, tempoField), '121');
    await tapVisible(tester, tempoDecrease);
    await tapVisible(tester, tempoDecrease);
    expect(fieldText(tester, tempoField), '119');

    await tapVisible(tester, logButton);
    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.tempoBpm, 119);
  });

  testWidgets('letters and symbols cannot be typed into the tempo', (
    tester,
  ) async {
    await startSession(tester);

    await tester.enterText(tempoField, '1a2-0.5');

    expect(fieldText(tester, tempoField), '1205');
    await tapVisible(tester, logButton);
    expect(find.text(_tempoError), findsOneWidget);
    verifyNever(session.logPiece(any));
  });

  // The tempo field draws no border, so the error text is the only cue.
  group('tempo error with the bundled fonts', () {
    setUpAll(loadV2Fonts);
    for (final (spanish, width) in [
      (false, 390.0),
      (false, 320.0),
      (true, 320.0),
    ]) {
      testWidgets('an out-of-range tempo shows its whole error in the error '
          'color below the pill (${spanish ? 'es, text ×1.3' : 'en'}, '
          '${width.toInt()} pt)', (tester) async {
        var message = _tempoError;
        if (spanish) {
          await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
          addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          message = AppLocale.es.buildSync().session.validation.tempoOutOfRange(
            min: 1,
            max: 300,
          );
        }
        await pumpEnsayoApp(
          tester,
          session: session,
          plan: plan,
          metrics: metrics,
        );
        tester.view.physicalSize = Size(width * 3, 2532);
        await tester.pumpAndSettle();
        if (spanish) {
          await tapVisible(
            tester,
            find.text(AppLocale.es.buildSync().quickStartCard.startSession),
          );
        } else {
          await startFromDashboard(tester);
        }

        await tester.enterText(tempoField, '0');
        await tapVisible(tester, logButton);
        final error = find.text(message);
        await tester.ensureVisible(error);
        await tester.pumpAndSettle();

        expect(error, findsOneWidget);
        expect(tester.takeException(), isNull);
        final paragraph = tester.renderObject<RenderParagraph>(error);
        expect(paragraph.didExceedMaxLines, isFalse, reason: 'clipped');
        final colors = Theme.of(tester.element(error)).colorScheme;
        expect(paragraph.text.style?.color, colors.error);
        final rect = tester.getRect(error);
        final screenWidth = tester.view.physicalSize.width / 3;
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(screenWidth));
        expect(rect.top, greaterThan(tester.getRect(tempoIncrease).top));
        expect(rect.top, greaterThan(tester.getRect(tempoDecrease).top));
        verifyNever(session.logPiece(any));
      });
    }
  });

  testWidgets('in dark appearance the chosen mood is still filled with the '
      'primary color and its label switches to onPrimary', (tester) async {
    await startSession(tester);
    getIt<ThemeCubit>().setTheme(SelectedTheme.dark);
    await tester.pumpAndSettle();

    await tapVisible(tester, moodChip('proud'));
    final colors = Theme.of(tester.element(moodChip('proud'))).colorScheme;
    expect(colors.brightness, Brightness.dark);
    final proud = tester.widget<ChoiceChip>(moodChip('proud'));
    expect(proud.selected, isTrue);
    expect(paintedChipFill(tester, moodChip('proud')), colors.primary);
    final label = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: moodChip('proud'),
        matching: find.text(en.session.mood.proud),
      ),
    );
    expect(label.text.style?.color, colors.onPrimary);
    expect(selected(tester, 'calm'), isFalse);
  });
}
