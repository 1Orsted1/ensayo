import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/logs_widget_harness.dart';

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
}
