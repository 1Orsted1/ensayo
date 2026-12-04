import 'package:ensayo/domain/plan/focus_tag.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/plan/piece_status.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/session/piece_log_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/app_harness.dart';

const _nocturne = Piece(
  id: 1,
  title: 'Nocturne',
  composer: 'Chopin',
  targetBpm: 72,
  tags: {FocusTag.technique},
);
const _gigue = Piece(id: 2, title: 'Gigue', status: PieceStatus.archived);
const _etude = Piece(id: 3, title: 'Etude', status: PieceStatus.polishing);

void main() {
  late MockISessionFacade session;
  late MockIPlanFacade plan;
  late MockIMetricsFacade metrics;

  setUp(() {
    session = MockISessionFacade();
    plan = MockIPlanFacade();
    metrics = MockIMetricsFacade();
    stubSessionStorage(session);
    stubPlan(plan, [_nocturne, _gigue, _etude]);
    stubMetrics(metrics);
  });

  testWidgets('the queue skips archived pieces, and logging every field '
      'saves those values, counts the piece and moves to the next piece', (
    tester,
  ) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);

    expect(find.text('PIECE 1 OF 2'), findsOneWidget);
    expect(find.text('Nocturne'), findsOneWidget);
    expect(find.text('Chopin'), findsOneWidget);
    expect(find.text(en.plan.tag.technique), findsOneWidget);
    expect(fieldText(tester, tempoField), '72');

    // Fifteen minutes on the piece prefill the duration with 15.
    await tester.pump(const Duration(minutes: 15));
    await tapVisible(tester, moodChip('inspired'));
    await tester.enterText(noteField, 'Rubato breathing');
    await tester.enterText(tempoField, '120');
    await scrollTo(tester, durationValue);
    expect(textOf(tester, durationValue), '15 ${en.session.minutesUnit}');
    await tapVisible(tester, logButton);

    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.pieceTitle, 'Nocturne');
    expect(log.songId, 1);
    expect(log.minutes, 15);
    expect(log.mood, PieceMood.inspired);
    expect(log.tempoBpm, 120);
    expect(log.note, 'Rubato breathing');

    await scrollTo(tester, find.text('1 piece completed'));
    expect(find.text('1 piece completed'), findsOneWidget);
    expect(find.text('PIECE 2 OF 2'), findsOneWidget);
    expect(find.text('Etude'), findsOneWidget);
    expect(find.text('Gigue'), findsNothing);
  });

  testWidgets('logging without touching any field saves the prefilled '
      'duration and tempo with no mood and no note', (tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);

    await tester.pump(const Duration(minutes: 12, seconds: 40));
    await tapVisible(tester, logButton);

    final log =
        verify(session.logPiece(captureAny)).captured.single as PieceLog;
    expect(log.minutes, 12);
    expect(log.tempoBpm, 72);
    expect(log.mood, isNull);
    expect(log.note, isNull);
  });

  // Spec: Active Session visual hierarchy — logger retains its five moods.
  testWidgets('the logger offers exactly Tough, Okay, Calm, Inspired and '
      'Proud as keyed ChoiceChips, and the chosen one is filled with the '
      'primary color while the rest are not', (tester) async {
    await pumpEnsayoApp(tester, session: session, plan: plan, metrics: metrics);
    await startFromDashboard(tester);

    final chips = find.descendant(
      of: find.byType(PieceLogForm),
      matching: find.byType(ChoiceChip),
    );
    expect(tester.widgetList<ChoiceChip>(chips).map((chip) => chip.key), [
      for (final mood in PieceMood.values) ValueKey('mood-${mood.name}'),
    ]);
    expect(
      [for (final mood in PieceMood.values) mood.name],
      ['tough', 'okay', 'calm', 'inspired', 'proud'],
    );
    for (final (mood, label) in [
      ('tough', en.session.mood.tough),
      ('okay', en.session.mood.okay),
      ('calm', en.session.mood.calm),
      ('inspired', en.session.mood.inspired),
      ('proud', en.session.mood.proud),
    ]) {
      expect(
        find.descendant(of: moodChip(mood), matching: find.text(label)),
        findsOneWidget,
      );
    }

    await tapVisible(tester, moodChip('calm'));
    final colors = Theme.of(tester.element(chips.first)).colorScheme;
    Color? labelColor(String mood, String label) => tester
        .renderObject<RenderParagraph>(
          find.descendant(of: moodChip(mood), matching: find.text(label)),
        )
        .text
        .style
        ?.color;

    final calm = tester.widget<ChoiceChip>(moodChip('calm'));
    expect(calm.selected, isTrue);
    expect(calm.selectedColor, colors.primary);
    expect(labelColor('calm', en.session.mood.calm), colors.onPrimary);
    final okay = tester.widget<ChoiceChip>(moodChip('okay'));
    expect(okay.selected, isFalse);
    expect(labelColor('okay', en.session.mood.okay), isNot(colors.onPrimary));
    // The unselected fill must differ from the chosen one.
    final unselectedFill = Theme.of(
      tester.element(chips.first),
    ).chipTheme.color?.resolve(<WidgetState>{});
    expect(unselectedFill, isNot(colors.primary));
  });
}
