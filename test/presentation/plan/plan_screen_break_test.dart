import 'package:ensayo/domain/plan/focus_tag.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/plan/piece_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/widgets/archived_piece_row.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_dark.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_light.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/plan_mocks.dart';
import '../../helpers/plan_widget_harness.dart';

void main() {
  late MockIPlanFacade facade;

  const learning = Piece(id: 2, title: 'Nocturne', composer: 'Chopin');
  const archived = Piece(
    id: 1,
    title: 'Old etude',
    status: PieceStatus.archived,
  );

  setUp(() => facade = MockIPlanFacade());

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  testWidgets('a failed load shows the message and retry instead of an empty '
      'plan, and retry recovers', (tester) async {
    when(facade.getPieces()).thenAnswer((_) async => throw Exception('db'));
    await pumpPlanApp(tester, facade);

    expect(find.text(en.plan.failure.load), findsOneWidget);
    expect(find.text(en.plan.empty.title), findsNothing);

    when(facade.getPieces()).thenAnswer((_) async => [learning]);
    await tester.tap(find.text(en.plan.failure.retry));
    await tester.pumpAndSettle();

    expect(find.text(en.plan.failure.load), findsNothing);
    expect(find.text('Nocturne'), findsOneWidget);
  });

  testWidgets('an empty plan shows the calm prompt with an add action', (
    tester,
  ) async {
    when(facade.getPieces()).thenAnswer((_) async => []);
    await pumpPlanApp(tester, facade);

    expect(find.text(en.plan.empty.title), findsOneWidget);
    expect(find.text(en.plan.empty.action), findsOneWidget);
    expect(find.text(en.plan.empty.noMatches), findsNothing);
  });

  testWidgets('a filter with no matches says so and keeps the chips visible', (
    tester,
  ) async {
    when(facade.getPieces()).thenAnswer((_) async => [learning]);
    await pumpPlanApp(tester, facade);

    await tester.tap(chip(en.plan.status.polishing));
    await tester.pumpAndSettle();

    expect(find.text(en.plan.empty.noMatches), findsOneWidget);
    expect(find.text(en.plan.empty.title), findsNothing);
    expect(find.byType(ChoiceChip), findsNWidgets(5));
    expect(
      tester.widget<ChoiceChip>(chip(en.plan.status.polishing)).selected,
      isTrue,
    );
  });

  testWidgets('All is selected by default and hides archived pieces; '
      'Archived shows only them', (tester) async {
    when(facade.getPieces()).thenAnswer((_) async => [learning, archived]);
    await pumpPlanApp(tester, facade);

    expect(
      tester.widget<ChoiceChip>(chip(en.plan.filter.all)).selected,
      isTrue,
    );
    expect(find.text('Nocturne'), findsOneWidget);
    expect(find.text('Old etude'), findsNothing);

    await tester.tap(chip(en.plan.status.archived));
    await tester.pumpAndSettle();

    expect(find.text('Old etude'), findsOneWidget);
    expect(find.text('Nocturne'), findsNothing);
  });

  testWidgets('a plan holding only archived pieces under All is "no matches", '
      'not the first-run prompt', (tester) async {
    when(facade.getPieces()).thenAnswer((_) async => [archived]);
    await pumpPlanApp(tester, facade);

    expect(find.text(en.plan.empty.noMatches), findsOneWidget);
    expect(find.text('Old etude'), findsNothing);
  });

  testWidgets('a piece with no composer or tempo shows no placeholders', (
    tester,
  ) async {
    when(
      facade.getPieces(),
    ).thenAnswer((_) async => const [Piece(id: 1, title: 'Bach')]);
    await pumpPlanApp(tester, facade);

    final card = find.byType(Card);
    final texts = tester
        .widgetList<Text>(
          find.descendant(of: card, matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .toList();
    // V2 puts the status pill above the title; only the content matters.
    expect(
      texts,
      unorderedEquals(['Bach', en.plan.status.learning.toUpperCase()]),
    );
  });

  testWidgets('the longest allowed title and composer with unicode render on '
      'a phone without overflowing', (tester) async {
    when(facade.getPieces()).thenAnswer(
      (_) async => [
        Piece(
          id: 1,
          title: '荒城の月 Gymnopédie ${'W' * 59}',
          composer: 'Ñ' * 60,
          status: PieceStatus.performanceReady,
          targetBpm: 300,
          tags: {...FocusTag.values},
        ),
      ],
    );
    await pumpPlanApp(tester, facade);

    expect(tester.takeException(), isNull);
    expect(find.text('300'), findsOneWidget);
  });

  testWidgets('in Spanish the list shows statuses and tags in Spanish', (
    tester,
  ) async {
    // Spanish strings are a deferred library, so load them for real.
    final es = (await tester.runAsync(() => AppLocale.es.build()))!;
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
    addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
    when(facade.getPieces()).thenAnswer(
      (_) async => const [
        Piece(id: 1, title: 'Gigue', tags: {FocusTag.sightReading}),
      ],
    );
    await pumpPlanApp(tester, facade);

    expect(find.text(es.plan.status.learning.toUpperCase()), findsOneWidget);
    expect(find.text(es.plan.tag.sightReading), findsOneWidget);
    expect(find.text(en.plan.tag.sightReading), findsNothing);
    expect(find.text(es.plan.status.performanceReady), findsOneWidget); // chip
  });

  // Spec: Unsupported V2 elements remain absent.
  testWidgets('fully filled pieces in every status show no difficulty, '
      'mastery, percentage, last-practiced or overflow-menu content', (
    tester,
  ) async {
    final pieces = [
      for (final status in PieceStatus.values)
        Piece(
          id: status.index + 1,
          title: 'Piece ${status.name}',
          composer: 'Composer',
          status: status,
          targetBpm: 96,
          tags: {...FocusTag.values},
        ),
    ];
    when(facade.getPieces()).thenAnswer((_) async => pieces);
    await pumpPlanApp(tester, facade);

    final unsupported = RegExp(
      r'%|difficult|mastery|last practiced|\bago\b|dificultad|dominio|'
      r'última vez|\bhace\b',
      caseSensitive: false,
    );
    void expectNothingUnsupported(String when) {
      final texts = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((r) => r.text.toPlainText());
      for (final text in texts) {
        expect(unsupported.hasMatch(text), isFalse, reason: '$when: "$text"');
      }
      expect(find.byType(PopupMenuButton), findsNothing, reason: when);
      expect(find.byIcon(Icons.more_vert), findsNothing, reason: when);
      expect(find.byIcon(Icons.more_horiz), findsNothing, reason: when);
      expect(find.byType(LinearProgressIndicator), findsNothing, reason: when);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(Slider), findsNothing, reason: when);
    }

    expectNothingUnsupported('All');
    await tester.tap(chip(en.plan.status.archived));
    await tester.pumpAndSettle();
    expect(find.byType(ArchivedPieceRow), findsOneWidget);
    expectNothingUnsupported('Archived');
  });

  testWidgets('rapid filter taps settle on the last chip tapped', (
    tester,
  ) async {
    when(facade.getPieces()).thenAnswer((_) async => [learning, archived]);
    await pumpPlanApp(tester, facade);

    for (final label in [
      en.plan.status.archived,
      en.plan.status.polishing,
      en.plan.filter.all,
      en.plan.status.archived,
    ]) {
      await tester.tap(chip(label));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    final selected = tester
        .widgetList<ChoiceChip>(find.byType(ChoiceChip))
        .where((c) => c.selected);
    expect(selected, hasLength(1));
    expect(
      tester.widget<ChoiceChip>(chip(en.plan.status.archived)).selected,
      isTrue,
    );
    expect(find.text('Old etude'), findsOneWidget);
    expect(find.text('Nocturne'), findsNothing);
  });

  // Spec: Responsive and localized presentation.
  group('Spanish long content stays readable and reachable', () {
    // Measure with the bundled V2 fonts; the default test font's square
    // glyphs are far wider than real text.
    setUpAll(() async {
      Future<void> load(String family, List<String> files) async {
        final loader = FontLoader(family);
        for (final f in files) {
          loader.addFont(rootBundle.load('assets/fonts/$f'));
        }
        await loader.load();
      }

      await load('Inter', [
        for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'])
          'inter/Inter-$w.ttf',
      ]);
      await load('Manrope', [
        'manrope/Manrope-Bold.ttf',
        'manrope/Manrope-ExtraBold.ttf',
      ]);
    });

    final longPieces = [
      Piece(
        id: 1,
        title:
            'Preludio y fuga en do sostenido menor, BWV 849 — 荒城の月 '
            '${'Ñ' * 24}',
        composer: 'Johann Sebastian Bach (arr. Ferruccio Busoni) Ü',
        targetBpm: 300,
        tags: {...FocusTag.values},
      ),
      const Piece(
        id: 2,
        title: 'Estudio trascendental n.º 4 «Mazeppa»',
        composer: 'Franz Liszt',
        status: PieceStatus.polishing,
        targetBpm: 40,
        tags: {FocusTag.sightReading, FocusTag.improvisation},
      ),
      Piece(
        id: 3,
        title: 'Gymnopédie n.º 1 ${'É' * 30}',
        status: PieceStatus.performanceReady,
        tags: {...FocusTag.values},
      ),
      const Piece(
        id: 4,
        title: 'Sonata «Claro de luna», primer movimiento, adagio sostenuto',
        composer: 'Ludwig van Beethoven y otros compositores invitados',
        status: PieceStatus.archived,
        targetBpm: 60,
      ),
    ];

    for (final (themeName, theme) in [
      ('light', EnsayoThemeLight().getTheme()),
      ('dark', EnsayoThemeDark().getTheme()),
    ]) {
      for (final width in [390.0, 320.0]) {
        for (final scale in [1.0, 1.3]) {
          testWidgets('$themeName, ${width.toInt()} pt, text ×$scale', (
            tester,
          ) async {
            final es = (await tester.runAsync(() => AppLocale.es.build()))!;
            await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
            addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            when(facade.getPieces()).thenAnswer((_) async => longPieces);

            await pumpPlanApp(
              tester,
              facade,
              theme: theme,
              logicalSize: Size(width, 700),
            );

            void expectReadable(String when) {
              expect(tester.takeException(), isNull, reason: when);
              for (final element in find.byType(RichText).evaluate()) {
                final p = element.renderObject! as RenderParagraph;
                final text = p.text.toPlainText();
                expect(p.didExceedMaxLines, isFalse, reason: '$when: $text');
                if (!p.attached || !p.hasSize) continue;
                final rect = p.localToGlobal(Offset.zero) & p.size;
                expect(rect.left, greaterThanOrEqualTo(-0.5), reason: text);
                expect(
                  rect.right,
                  lessThanOrEqualTo(width + 0.5),
                  reason: text,
                );
              }
            }

            expectReadable('All, top');
            // Every filter chip is on screen and tappable.
            for (final c in tester.widgetList<ChoiceChip>(
              find.byType(ChoiceChip),
            )) {
              final rect = tester.getRect(find.byWidget(c));
              expect(rect.right, lessThanOrEqualTo(width + 0.5));
            }

            // Scrolled to the end, the FAB does not cover the last card.
            final list = tester
                .state<ScrollableState>(
                  find.descendant(
                    of: find.byType(ListView),
                    matching: find.byType(Scrollable),
                  ),
                )
                .position;
            // The extent is estimated until the lazy list lays out its end.
            do {
              list.jumpTo(list.maxScrollExtent);
              await tester.pumpAndSettle();
            } while (list.pixels < list.maxScrollExtent);
            expectReadable('All, end');
            final fab = tester.getRect(find.byType(FloatingActionButton));
            expect(fab.right, lessThanOrEqualTo(width));
            expect(fab.bottom, lessThanOrEqualTo(700));
            final lastCard = tester.getRect(
              find
                  .ancestor(
                    of: find.textContaining('Gymnopédie'),
                    matching: find.byType(Card),
                  )
                  .first,
            );
            expect(lastCard.bottom, lessThanOrEqualTo(fab.top));
            expect(
              find.descendant(
                of: find.byType(FloatingActionButton),
                matching: find.text(es.plan.addPiece),
              ),
              findsOneWidget,
            );

            // The compact archived row wraps too.
            list.jumpTo(0);
            await tester.pumpAndSettle();
            await tester.tap(chip(es.plan.status.archived));
            await tester.pumpAndSettle();
            expect(find.byType(ArchivedPieceRow), findsOneWidget);
            expectReadable('Archived');
          });
        }
      }
    }
  });
}
