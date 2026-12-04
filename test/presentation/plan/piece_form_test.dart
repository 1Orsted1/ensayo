import 'package:ensayo/domain/plan/focus_tag.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/plan/piece_status.dart';
import 'package:ensayo/presentation/plan/piece_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/plan_mocks.dart';
import '../../helpers/plan_widget_harness.dart';

void main() {
  const clairDeLune = Piece(
    id: 2,
    title: 'Clair de Lune',
    composer: 'Debussy',
    status: PieceStatus.polishing,
    targetBpm: 52,
    tags: {FocusTag.technique, FocusTag.repertoire},
  );

  // Spec: Add a piece / Add with all fields.
  testWidgets('adding a piece with every field stores it and returns to the '
      'plan with the piece on top', (tester) async {
    final facade = MockIPlanFacade();
    var stored = <Piece>[const Piece(id: 1, title: 'Gigue')];
    when(facade.getPieces()).thenAnswer((_) async => stored);
    const expected = Piece(
      title: 'Clair de Lune',
      composer: 'Debussy',
      status: PieceStatus.learning,
      targetBpm: 52,
      tags: {FocusTag.technique, FocusTag.repertoire},
    );
    when(facade.savePiece(any)).thenAnswer((inv) async {
      final saved = (inv.positionalArguments.single as Piece).copyWith(id: 2);
      stored = [saved, ...stored];
      return saved;
    });
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');

    await tester.enterText(titleField, 'Clair de Lune');
    await tester.enterText(composerField, 'Debussy');
    await tester.enterText(tempoField, '52');
    await tapVisible(
      tester,
      find.widgetWithText(FilterChip, en.plan.tag.technique),
    );
    await tapVisible(
      tester,
      find.widgetWithText(FilterChip, en.plan.tag.repertoire),
    );
    await tapVisible(tester, find.text(en.plan.form.save));

    verify(facade.savePiece(expected)).called(1);
    expect(find.byType(PieceForm), findsNothing);
    final titles = find.descendant(
      of: find.byType(Card),
      matching: find.textContaining(RegExp(r'^(Clair de Lune|Gigue)$')),
    );
    expect(tester.widgetList<Text>(titles).map((t) => t.data), [
      'Clair de Lune',
      'Gigue',
    ]);
  });

  // Spec: Piece form visual hierarchy.
  for (final (location, heading) in [
    ('/plan/new', en.plan.form.addTitle),
    ('/plan/2', en.plan.form.editTitle),
  ]) {
    testWidgets('$location shows its heading and helper in the body; the app '
        'bar keeps only a back button', (tester) async {
      final facade = MockIPlanFacade();
      when(facade.getPieces()).thenAnswer((_) async => [clairDeLune]);
      await pumpPlanApp(tester, facade, initialLocation: location);

      final appBar = find.byType(AppBar);
      expect(
        find.descendant(of: appBar, matching: find.byType(BackButton)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: appBar, matching: find.byType(Text)),
        findsNothing,
      );

      final body = find.byType(SingleChildScrollView);
      final headingText = find.descendant(
        of: body,
        matching: find.text(heading),
      );
      final helperText = find.descendant(
        of: body,
        matching: find.text(en.plan.form.helper),
      );
      expect(find.text(heading), findsOneWidget);
      expect(headingText, findsOneWidget);
      expect(helperText, findsOneWidget);
      expect(
        tester.getRect(headingText).bottom,
        lessThanOrEqualTo(tester.getRect(helperText).top),
      );
      expect(
        tester.getRect(helperText).bottom,
        lessThan(tester.getRect(titleField).top),
      );
    });
  }

  testWidgets('empty title and composer show their example hints under a '
      'floating label; typing hides the hint', (tester) async {
    final facade = MockIPlanFacade();
    when(facade.getPieces()).thenAnswer((_) async => []);
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');

    double hintOpacity(String hint) => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.text(hint),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    for (final (field, label, hint) in [
      (titleField, en.plan.form.titleLabel, en.plan.form.titleHint),
      (composerField, en.plan.form.composerLabel, en.plan.form.composerHint),
    ]) {
      final labelRect = tester.getRect(
        find.descendant(of: field, matching: find.text(label)),
      );
      final hintRect = tester.getRect(
        find.descendant(of: field, matching: find.text(hint)),
      );
      expect(hintOpacity(hint), 1, reason: hint);
      // Floated: the label sits on the outline, above the hint.
      expect(labelRect.center.dy, lessThan(hintRect.top), reason: label);
    }

    await tester.enterText(titleField, 'Nocturne');
    await tester.pumpAndSettle();
    expect(hintOpacity(en.plan.form.titleHint), 0);
    expect(hintOpacity(en.plan.form.composerHint), 1);
  });

  // Spec: Edit a piece — an untouched prefilled form saves what it loaded.
  testWidgets('saving a prefilled edit unchanged stores the same values', (
    tester,
  ) async {
    final facade = MockIPlanFacade();
    when(facade.getPieces()).thenAnswer((_) async => [clairDeLune]);
    when(
      facade.savePiece(any),
    ).thenAnswer((inv) async => inv.positionalArguments.single as Piece);
    await pumpPlanApp(tester, facade, initialLocation: '/plan/2');

    await tapVisible(tester, find.text(en.plan.form.save));

    verify(facade.savePiece(clairDeLune)).called(1);
    expect(find.byType(PieceForm), findsNothing);
  });
}
