import 'package:ensayo/domain/plan/focus_tag.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/plan/piece_status.dart';
import 'package:ensayo/presentation/plan/piece_form.dart';
import 'package:ensayo/presentation/plan/widgets/archived_piece_row.dart';
import 'package:ensayo/presentation/plan/widgets/status_pill.dart';
import 'package:ensayo/presentation/plan/widgets/tag_label.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_dark.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_light.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/plan_mocks.dart';
import '../../helpers/plan_widget_harness.dart';

void main() {
  // Spec: Plan list (each item shows title, composer, status pill, tempo with
  // its unit, and focus tags).
  testWidgets('a piece shows as a card with all its values', (tester) async {
    final facade = MockIPlanFacade();
    when(facade.getPieces()).thenAnswer(
      (_) async => const [
        Piece(
          id: 1,
          title: 'Clair de Lune',
          composer: 'Debussy',
          targetBpm: 52,
          tags: {FocusTag.technique, FocusTag.repertoire},
        ),
      ],
    );

    await pumpPlanApp(tester, facade);

    final card = find.byType(Card);
    Finder inCard(String text) =>
        find.descendant(of: card, matching: find.text(text));
    expect(inCard('Clair de Lune'), findsOneWidget);
    expect(inCard('Debussy'), findsOneWidget);
    expect(inCard(en.plan.status.learning.toUpperCase()), findsOneWidget);
    expect(inCard('52'), findsOneWidget);
    expect(inCard(en.plan.bpmUnit), findsOneWidget);
    expect(inCard(en.plan.tag.technique), findsOneWidget);
    expect(inCard(en.plan.tag.repertoire), findsOneWidget);
  });

  group('V2 card hierarchy', () {
    const learning = Piece(id: 1, title: 'Nocturne', composer: 'Chopin');
    const polishing = Piece(
      id: 2,
      title: 'Arabesque',
      status: PieceStatus.polishing,
    );
    const ready = Piece(
      id: 3,
      title: 'Gymnopédie',
      status: PieceStatus.performanceReady,
    );
    const archived = Piece(
      id: 4,
      title: 'Old etude',
      composer: 'Czerny',
      status: PieceStatus.archived,
      targetBpm: 120,
      tags: {FocusTag.technique},
    );

    Card cardOf(WidgetTester tester, String title) => tester.widget<Card>(
      find.ancestor(of: find.text(title), matching: find.byType(Card)),
    );

    for (final (name, theme) in [
      ('light', EnsayoThemeLight().getTheme()),
      ('dark', EnsayoThemeDark().getTheme()),
    ]) {
      // Spec: Plan visual hierarchy (V2 tonal cards).
      testWidgets('$name: Performance Ready cards get the mint container fill '
          'and other active cards the tonal fill', (tester) async {
        final facade = MockIPlanFacade();
        when(
          facade.getPieces(),
        ).thenAnswer((_) async => const [learning, polishing, ready]);
        await pumpPlanApp(tester, facade, theme: theme);

        final scheme = theme.colorScheme;
        expect(cardOf(tester, 'Gymnopédie').color, scheme.primaryContainer);
        expect(cardOf(tester, 'Nocturne').color, scheme.surfaceContainer);
        expect(cardOf(tester, 'Arabesque').color, scheme.surfaceContainer);
        expect(scheme.primaryContainer, isNot(scheme.surfaceContainer));
      });
    }

    testWidgets('under the Archived filter a piece renders as the compact row '
        'with its title, status and composer', (tester) async {
      final facade = MockIPlanFacade();
      when(facade.getPieces()).thenAnswer((_) async => const [archived]);
      await pumpPlanApp(tester, facade);

      await tester.tap(
        find.widgetWithText(ChoiceChip, en.plan.status.archived),
      );
      await tester.pumpAndSettle();

      final row = find.byType(ArchivedPieceRow);
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text('Old etude')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text('${en.plan.status.archived} · Czerny'),
        ),
        findsOneWidget,
      );
      // Compact: no roomy-card pill, tempo block or tag labels.
      expect(find.byType(StatusPill), findsNothing);
      expect(find.byType(TagLabel), findsNothing);
      expect(find.text('120'), findsNothing);
    });
  });

  // Spec: Plan visual hierarchy (Add Piece action).
  testWidgets('the extended Add piece button keeps its tooltip and opens the '
      'empty form', (tester) async {
    final facade = MockIPlanFacade();
    when(facade.getPieces()).thenAnswer((_) async => const []);
    await pumpPlanApp(tester, facade);

    final fab = find.byType(FloatingActionButton);
    expect(tester.widget<FloatingActionButton>(fab).isExtended, isTrue);
    expect(
      find.descendant(of: fab, matching: find.text(en.plan.addPiece)),
      findsOneWidget,
    );
    expect(find.byTooltip(en.plan.form.addTitle), findsOneWidget);

    await tester.tap(find.byTooltip(en.plan.form.addTitle));
    await tester.pumpAndSettle();

    expect(find.byType(PieceForm), findsOneWidget);
    expect(fieldText(tester, titleField), isEmpty);
  });

  // Spec: existing practice-plan filtering, still on ChoiceChips.
  testWidgets('each status ChoiceChip shows only its pieces and All returns '
      'every active piece', (tester) async {
    final facade = MockIPlanFacade();
    when(facade.getPieces()).thenAnswer(
      (_) async => const [
        Piece(id: 1, title: 'L piece'),
        Piece(id: 2, title: 'P piece', status: PieceStatus.polishing),
        Piece(id: 3, title: 'R piece', status: PieceStatus.performanceReady),
        Piece(id: 4, title: 'A piece', status: PieceStatus.archived),
      ],
    );
    await pumpPlanApp(tester, facade);

    expect(find.byType(ChoiceChip), findsNWidgets(5));
    const all = ['L piece', 'P piece', 'R piece', 'A piece'];
    final cases = {
      en.plan.status.learning: 'L piece',
      en.plan.status.polishing: 'P piece',
      en.plan.status.performanceReady: 'R piece',
      en.plan.status.archived: 'A piece',
    };
    for (final MapEntry(key: label, value: only) in cases.entries) {
      await tester.tap(find.widgetWithText(ChoiceChip, label));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
            .selected,
        isTrue,
        reason: label,
      );
      for (final title in all) {
        expect(
          find.text(title),
          title == only ? findsOneWidget : findsNothing,
          reason: '$label → $title',
        );
      }
    }

    await tester.tap(find.widgetWithText(ChoiceChip, en.plan.filter.all));
    await tester.pumpAndSettle();
    expect(find.text('L piece'), findsOneWidget);
    expect(find.text('P piece'), findsOneWidget);
    expect(find.text('R piece'), findsOneWidget);
    expect(find.text('A piece'), findsNothing);
  });
}
