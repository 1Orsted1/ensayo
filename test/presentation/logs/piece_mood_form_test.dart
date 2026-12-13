import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:ensayo/presentation/session/widgets/mood_picker_field.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_dark.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_light.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/logs_widget_harness.dart';
import '../../helpers/painted_chip.dart';

void main() {
  testWidgets('the prefilled editor changes, assigns and clears a saved mood '
      'and keeps every other log value', (tester) async {
    final facade = MockISessionFacade();
    stubSessionStorage(facade, [
      finishedDetails(7, [
        savedLog(
          1,
          title: 'Nocturne',
          mood: PieceMood.calm,
          minutes: 15,
          tempoBpm: 72,
          note: 'Rubato breathing',
        ),
        savedLog(2, title: 'Etude', minutes: 9, tempoBpm: null),
      ]),
    ]);
    await pumpLogsApp(tester, facade, initialLocation: '/logs/7');

    Future<void> edit(int logId, Future<void> Function() choose) async {
      await tester.tap(pieceLogEdit(logId));
      await tester.pumpAndSettle();
      await choose();
      await tester.pumpAndSettle();
      await tester.tap(moodSave);
      await tester.pumpAndSettle();
      expect(find.byType(PieceMoodForm), findsNothing);
    }

    // Change: Calm -> Proud, starting from a prefilled Calm.
    await edit(1, () async {
      expect(chipSelected(tester, 'calm'), isTrue);
      await tester.tap(moodChip('proud'));
    });
    expect(moodText(tester, 1), en.session.mood.proud);

    // Assign: empty -> Inspired.
    await edit(2, () async {
      for (final mood in PieceMood.values) {
        expect(chipSelected(tester, mood.name), isFalse);
      }
      await tester.tap(moodChip('inspired'));
    });
    expect(moodText(tester, 2), en.session.mood.inspired);

    // Clear: Proud -> No mood via Remove mood, then Save.
    await edit(1, () => tester.tap(moodRemove));
    expect(moodText(tester, 1), en.logs.noMood);

    verifyInOrder([
      facade.updatePieceMood(logId: 1, mood: PieceMood.proud),
      facade.updatePieceMood(logId: 2, mood: PieceMood.inspired),
      facade.updatePieceMood(logId: 1, mood: null),
    ]);
    expect(find.text('Nocturne'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('72 ${en.plan.bpmUnit}'), findsOneWidget);
    expect(find.text('Rubato breathing'), findsOneWidget);
    expect(find.text('Etude'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('2 pieces'), findsOneWidget);
  });

  // The editor shares the Active Session logger's restyled picker.
  // Needs the app's themes: their chip color is what can hide the accent.
  for (final (mode, theme) in [
    ('light', EnsayoThemeLight().getTheme()),
    ('dark', EnsayoThemeDark().getTheme()),
  ]) {
    testWidgets('the editor shows the shared picker: the five moods as keyed '
        'ChoiceChips in order, the saved one filled with the primary color '
        'and readable ($mode)', (tester) async {
      final facade = MockISessionFacade();
      stubSessionStorage(facade, [
        finishedDetails(7, [
          savedLog(1, title: 'Nocturne', mood: PieceMood.okay),
        ]),
      ]);
      await pumpLogsApp(
        tester,
        facade,
        initialLocation: '/logs/7',
        theme: theme,
      );
      await tester.tap(pieceLogEdit(1));
      await tester.pumpAndSettle();

      final picker = find.descendant(
        of: find.byType(PieceMoodForm),
        matching: find.byType(MoodPickerField),
      );
      expect(picker, findsOneWidget);
      final chips = find.descendant(
        of: picker,
        matching: find.byType(ChoiceChip),
      );
      expect(tester.widgetList<ChoiceChip>(chips).map((chip) => chip.key), [
        for (final mood in PieceMood.values) ValueKey('mood-${mood.name}'),
      ]);

      final colors = Theme.of(tester.element(picker)).colorScheme;
      final okay = tester.widget<ChoiceChip>(moodChip('okay'));
      expect(okay.selected, isTrue);
      final fill = paintedChipFill(tester, moodChip('okay'));
      expect(fill, colors.primary);
      final label = chipLabelColor(
        tester,
        moodChip('okay'),
        en.session.mood.okay,
      );
      expect(label, colors.onPrimary);
      expect(contrastRatio(label, fill), greaterThanOrEqualTo(4.5));
      for (final mood in PieceMood.values.where((m) => m != PieceMood.okay)) {
        expect(chipSelected(tester, mood.name), isFalse, reason: mood.name);
      }
    });
  }
}
