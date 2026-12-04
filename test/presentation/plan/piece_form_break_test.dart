import 'dart:async';

import 'package:ensayo/domain/plan/focus_tag.dart';
import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/plan/piece_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/piece_form.dart';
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

  const clairDeLune = Piece(
    id: 2,
    title: 'Clair de Lune',
    composer: 'Debussy',
    targetBpm: 52,
    tags: {FocusTag.technique, FocusTag.repertoire},
  );

  final formIsOpen = find.byType(PieceForm);
  final saveButton = find.text(en.plan.form.save);
  Finder tagChip(String label) => find.widgetWithText(FilterChip, label);
  Finder statusChip(String label) => find.widgetWithText(ChoiceChip, label);

  setUp(() {
    facade = MockIPlanFacade();
    when(facade.getPieces()).thenAnswer((_) async => [clairDeLune]);
  });

  testWidgets('double-tapping save stores the piece only once', (tester) async {
    final save = Completer<Piece>();
    when(facade.savePiece(any)).thenAnswer((_) => save.future);
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');

    await tester.enterText(titleField, 'Nocturne');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.tap(saveButton, warnIfMissed: false); // same frame
    await tester.pump();
    await tester.tap(saveButton, warnIfMissed: false); // next frame
    await tester.pump();
    save.complete(const Piece(id: 3, title: 'Nocturne'));
    await tester.pumpAndSettle();

    verify(facade.savePiece(any)).called(1);
    expect(formIsOpen, findsNothing);
  });

  testWidgets('a failed save keeps every input and a second try succeeds', (
    tester,
  ) async {
    var attempts = 0;
    when(facade.savePiece(any)).thenAnswer((inv) async {
      if (++attempts == 1) throw Exception('disk full');
      return (inv.positionalArguments.single as Piece).copyWith(id: 3);
    });
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');

    await tester.enterText(titleField, 'Nocturne');
    await tester.enterText(tempoField, '60');
    await tapVisible(tester, statusChip(en.plan.status.polishing));
    await tapVisible(tester, tagChip(en.plan.tag.theory));
    await tapVisible(tester, saveButton);

    expect(find.text(en.plan.failure.save), findsOneWidget);
    expect(formIsOpen, findsOneWidget);
    expect(fieldText(tester, titleField), 'Nocturne');
    expect(fieldText(tester, tempoField), '60');
    expect(
      tester.widget<ChoiceChip>(statusChip(en.plan.status.polishing)).selected,
      isTrue,
    );
    expect(
      tester.widget<FilterChip>(tagChip(en.plan.tag.theory)).selected,
      isTrue,
    );

    await tapVisible(tester, saveButton);

    verify(
      facade.savePiece(
        const Piece(
          title: 'Nocturne',
          status: PieceStatus.polishing,
          targetBpm: 60,
          tags: {FocusTag.theory},
        ),
      ),
    ).called(2);
    expect(formIsOpen, findsNothing);
  });

  testWidgets('a blank title and a tempo of 0 show both errors and store '
      'nothing; fixing them saves the trimmed values', (tester) async {
    when(facade.savePiece(any)).thenAnswer(
      (inv) async => (inv.positionalArguments.single as Piece).copyWith(id: 3),
    );
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');

    await tester.enterText(titleField, '   ');
    await tester.enterText(tempoField, '0');
    await tapVisible(tester, saveButton);

    expect(find.text(en.plan.validation.titleRequired), findsOneWidget);
    expect(
      find.text(en.plan.validation.bpmOutOfRange(min: 1, max: 300)),
      findsOneWidget,
    );
    verifyNever(facade.savePiece(any));
    expect(formIsOpen, findsOneWidget);

    await tester.enterText(titleField, '  Gigue  ');
    await tester.enterText(tempoField, '300');
    await tapVisible(tester, saveButton);

    verify(
      facade.savePiece(const Piece(title: 'Gigue', targetBpm: 300)),
    ).called(1);
    expect(formIsOpen, findsNothing);
  });

  testWidgets('non-digits typed or pasted into tempo never reach storage', (
    tester,
  ) async {
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');
    await tester.enterText(titleField, 'Gigue');

    await tester.enterText(tempoField, 'fast');
    expect(fieldText(tester, tempoField), isEmpty);

    await tester.enterText(tempoField, '52.5'); // pasted decimal
    await tapVisible(tester, saveButton);

    expect(
      find.text(en.plan.validation.bpmOutOfRange(min: 1, max: 300)),
      findsOneWidget,
    );
    verifyNever(facade.savePiece(any));
  });

  testWidgets('typing a title and discarding adds nothing', (tester) async {
    await pumpPlanApp(tester, facade, initialLocation: '/plan/new');

    await tester.enterText(titleField, 'Bach');
    await tapVisible(tester, find.text(en.plan.form.discard));

    expect(formIsOpen, findsNothing);
    expect(find.text('Bach'), findsNothing);
    verifyNever(facade.savePiece(any));
  });

  testWidgets('editing: changing status, removing a tag and clearing the '
      'tempo saves exactly that', (tester) async {
    when(
      facade.savePiece(any),
    ).thenAnswer((inv) async => inv.positionalArguments.single as Piece);
    await pumpPlanApp(tester, facade, initialLocation: '/plan/2');

    expect(fieldText(tester, titleField), 'Clair de Lune');
    expect(fieldText(tester, composerField), 'Debussy');
    expect(fieldText(tester, tempoField), '52');

    await tester.enterText(tempoField, '');
    await tapVisible(tester, statusChip(en.plan.status.polishing));
    await tapVisible(tester, tagChip(en.plan.tag.repertoire));
    await tapVisible(tester, saveButton);

    verify(
      facade.savePiece(
        const Piece(
          id: 2,
          title: 'Clair de Lune',
          composer: 'Debussy',
          status: PieceStatus.polishing,
          tags: {FocusTag.technique},
        ),
      ),
    ).called(1);
    expect(formIsOpen, findsNothing);
  });

  testWidgets('cancelling the delete confirmation keeps the piece and the '
      'form', (tester) async {
    await pumpPlanApp(tester, facade, initialLocation: '/plan/2');

    await tapVisible(tester, find.text(en.plan.form.delete));
    await tester.tap(find.text(en.plan.deleteDialog.cancel));
    await tester.pumpAndSettle();

    verifyNever(facade.deletePiece(any));
    expect(formIsOpen, findsOneWidget);
    expect(fieldText(tester, titleField), 'Clair de Lune');
  });

  testWidgets('a failed delete shows a message, stays on the form and leaves '
      'the plan unchanged', (tester) async {
    when(facade.deletePiece(2)).thenAnswer((_) async => throw Exception('db'));
    await pumpPlanApp(tester, facade, initialLocation: '/plan/2');

    await tapVisible(tester, find.text(en.plan.form.delete));
    await tester.tap(find.text(en.plan.deleteDialog.confirm));
    await tester.pumpAndSettle();

    expect(find.text(en.plan.failure.delete), findsOneWidget);
    expect(formIsOpen, findsOneWidget);

    await tapVisible(tester, find.text(en.plan.form.discard));
    expect(find.text('Clair de Lune'), findsOneWidget);
  });

  testWidgets('opening a piece before the plan has loaded waits, then '
      'prefills the form', (tester) async {
    final load = Completer<List<Piece>>();
    when(facade.getPieces()).thenAnswer((_) => load.future);
    await pumpPlanApp(
      tester,
      facade,
      initialLocation: '/plan/2',
      settle: false,
    );

    expect(find.byType(CircularProgressIndicator), findsWidgets);
    expect(titleField, findsNothing);

    load.complete([clairDeLune]);
    await tester.pumpAndSettle();

    expect(fieldText(tester, titleField), 'Clair de Lune');
    expect(find.text(en.plan.form.delete), findsOneWidget);
  });

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  bool enabled(WidgetTester tester, String label) =>
      tester.widget<ButtonStyleButton>(button(label)).enabled;

  /// True when a tap at the centre of [finder] reaches it, not an overlay.
  bool isHittable(WidgetTester tester, Finder finder) {
    final target = tester.renderObject(finder);
    final result = HitTestResult();
    tester.binding.hitTestInView(
      result,
      tester.getCenter(finder),
      tester.view.viewId,
    );
    return result.path.any((entry) => entry.target == target);
  }

  ScrollableState formScroll(WidgetTester tester) => tester.state(
    find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );

  for (final location in ['/plan/new', '/plan/2']) {
    testWidgets('$location offers no difficulty or mastery-goal control', (
      tester,
    ) async {
      await pumpPlanApp(tester, facade, initialLocation: location);

      expect(
        find.textContaining(
          RegExp('difficult|mastery|master|level', caseSensitive: false),
        ),
        findsNothing,
      );
      // Only title, composer and tempo are typed; status and tags are chips.
      expect(find.byType(EditableText), findsNWidgets(3));
      expect(find.byType(ChoiceChip), findsNWidgets(PieceStatus.values.length));
      expect(find.byType(FilterChip), findsNWidgets(FocusTag.values.length));
      for (final type in [
        Slider,
        RangeSlider,
        DropdownButton<Object>,
        Switch,
        Checkbox,
        Radio<Object>,
        SegmentedButton<Object>,
      ]) {
        expect(find.byType(type), findsNothing, reason: '$type');
      }
      expect(find.byWidgetPredicate((w) => w is Slider), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is DropdownButton || w is DropdownMenu || w is Radio,
        ),
        findsNothing,
      );
    });
  }

  group('failure snackbar', () {
    setUpAll(loadBundledFonts);

    for (final (width, height, scale) in [
      (390.0, 844.0, 1.0),
      (320.0, 568.0, 1.3),
    ]) {
      testWidgets('at ${width.toInt()} pt, text ×$scale, the failure snackbar '
          'leaves Save tappable for the retry', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        var attempts = 0;
        when(facade.savePiece(any)).thenAnswer((inv) async {
          if (++attempts == 1) throw Exception('disk full');
          return (inv.positionalArguments.single as Piece).copyWith(id: 3);
        });
        await pumpPlanApp(
          tester,
          facade,
          initialLocation: '/plan/new',
          theme: EnsayoThemeLight().getTheme(),
          logicalSize: Size(width, height),
        );

        await tester.enterText(titleField, 'Nocturne');
        await tapVisible(tester, saveButton);

        expect(find.byType(SnackBar), findsOneWidget);
        // The visible bar, not the transparent margin around it.
        final snackBar = find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first;
        final save = button(en.plan.form.save);
        final saveLabel = find.text(en.plan.form.save);
        expect(enabled(tester, en.plan.form.save), isTrue);
        expect(
          tester.getRect(saveLabel).overlaps(tester.getRect(snackBar)),
          isFalse,
          reason:
              'save label ${tester.getRect(saveLabel)} vs snackbar '
              '${tester.getRect(snackBar)}',
        );
        expect(isHittable(tester, save), isTrue);

        // Retry straight away, without scrolling or waiting out the snackbar.
        await tester.tap(save);
        await tester.pumpAndSettle();

        verify(facade.savePiece(any)).called(2);
        expect(formIsOpen, findsNothing);
      });
    }
  });

  testWidgets('while a save is in flight Save, Discard and Delete are '
      'disabled and Discard cannot leave', (tester) async {
    final save = Completer<Piece>();
    when(facade.savePiece(any)).thenAnswer((_) => save.future);
    await pumpPlanApp(tester, facade, initialLocation: '/plan/2');

    await tapVisible(tester, saveButton);
    // pumpAndSettle in tapVisible keeps the save pending.
    for (final label in [
      en.plan.form.save,
      en.plan.form.discard,
      en.plan.form.delete,
    ]) {
      expect(enabled(tester, label), isFalse, reason: label);
    }
    await tester.tap(find.text(en.plan.form.discard), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(formIsOpen, findsOneWidget);

    save.completeError(Exception('disk full'));
    await tester.pumpAndSettle();

    expect(find.text(en.plan.failure.save), findsOneWidget);
    for (final label in [
      en.plan.form.save,
      en.plan.form.discard,
      en.plan.form.delete,
    ]) {
      expect(enabled(tester, label), isTrue, reason: label);
    }
  });

  testWidgets('while a confirmed delete is in flight every action is '
      'disabled; a failure re-enables them', (tester) async {
    final delete = Completer<void>();
    when(facade.deletePiece(2)).thenAnswer((_) => delete.future);
    await pumpPlanApp(tester, facade, initialLocation: '/plan/2');

    await tapVisible(tester, find.text(en.plan.form.delete));
    await tester.tap(find.text(en.plan.deleteDialog.confirm));
    await tester.pumpAndSettle();

    for (final label in [
      en.plan.form.save,
      en.plan.form.discard,
      en.plan.form.delete,
    ]) {
      expect(enabled(tester, label), isFalse, reason: label);
    }
    await tester.tap(saveButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    verifyNever(facade.savePiece(any));

    delete.completeError(Exception('db'));
    await tester.pumpAndSettle();

    expect(find.text(en.plan.failure.delete), findsOneWidget);
    expect(formIsOpen, findsOneWidget);
    verify(facade.deletePiece(2)).called(1);
    for (final label in [
      en.plan.form.save,
      en.plan.form.discard,
      en.plan.form.delete,
    ]) {
      expect(enabled(tester, label), isTrue, reason: label);
    }
  });

  group('Spanish, narrow and enlarged, with and without the keyboard', () {
    setUpAll(loadBundledFonts);

    // An 80-character title, the most the form accepts.
    final longPiece = Piece(
      id: 2,
      title: 'Sonata «Claro de luna», primer movimiento, adagio ${'É' * 30}',
      composer: 'Ludwig van Beethoven y otros compositores invitado',
      status: PieceStatus.performanceReady,
      targetBpm: 300,
      tags: {...FocusTag.values},
    );
    // 300 pt, a typical phone keyboard with suggestions.
    const keyboard = 300.0;

    for (final (themeName, theme) in [
      ('light', EnsayoThemeLight().getTheme()),
      ('dark', EnsayoThemeDark().getTheme()),
    ]) {
      for (final location in ['/plan/new', '/plan/2']) {
        for (final (width, height, scale, keyboardUp) in [
          (390.0, 844.0, 1.0, false),
          (320.0, 568.0, 1.3, false),
          (320.0, 568.0, 1.3, true),
        ]) {
          testWidgets('$themeName $location at ${width.toInt()} pt, text '
              '×$scale${keyboardUp ? ', keyboard up' : ''}', (tester) async {
            final es = (await tester.runAsync(() => AppLocale.es.build()))!;
            await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
            addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            when(facade.getPieces()).thenAnswer((_) async => [longPiece]);
            await pumpPlanApp(
              tester,
              facade,
              initialLocation: location,
              theme: theme,
              logicalSize: Size(width, height),
            );

            // Long Spanish validation messages on both typed fields.
            // Add blanks the title; Edit keeps its long one.
            final adding = location == '/plan/new';
            if (adding) await tester.enterText(titleField, '');
            await tester.enterText(tempoField, '301');
            await tapVisible(tester, find.text(es.plan.form.save));
            expect(
              find.text(es.plan.validation.titleRequired),
              adding ? findsOneWidget : findsNothing,
            );
            expect(
              find.text(es.plan.validation.bpmOutOfRange(min: 1, max: 300)),
              findsOneWidget,
            );

            var bottom = height;
            if (keyboardUp) {
              formScroll(tester).position.jumpTo(0);
              await tester.pumpAndSettle();
              await tester.showKeyboard(titleField);
              tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
              await tester.pumpAndSettle();
              bottom -= keyboard;
            }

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

            // Walk the whole form top to bottom.
            final position = formScroll(tester).position;
            position.jumpTo(0);
            await tester.pumpAndSettle();
            expectReadable('top');
            while (position.pixels < position.maxScrollExtent) {
              position.jumpTo(
                (position.pixels + position.viewportDimension / 2).clamp(
                  0,
                  position.maxScrollExtent,
                ),
              );
              await tester.pumpAndSettle();
              expectReadable('at ${position.pixels}');
            }

            // At the end every action is fully above the keyboard and tappable.
            final actions = [
              es.plan.form.save,
              es.plan.form.discard,
              if (!adding) es.plan.form.delete,
            ];
            final appBarBottom = tester.getRect(find.byType(AppBar)).bottom;
            for (final label in actions) {
              final rect = tester.getRect(button(label));
              expect(
                rect.top,
                greaterThanOrEqualTo(appBarBottom),
                reason: label,
              );
              expect(
                rect.bottom,
                lessThanOrEqualTo(bottom + 0.5),
                reason: label,
              );
              expect(rect.right, lessThanOrEqualTo(width + 0.5), reason: label);
              expect(isHittable(tester, button(label)), isTrue, reason: label);
            }
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    for (final (width, scale, skip) in [
      (390.0, 1.0, false),
      // 5.F1 (fixed): hints used to clip to one line here.
      (320.0, 1.3, false),
    ]) {
      testWidgets(
        'the example hints show in full at ${width.toInt()} pt, '
        'text ×$scale',
        skip: skip,
        (tester) async {
          final es = (await tester.runAsync(() => AppLocale.es.build()))!;
          await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
          addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpPlanApp(
            tester,
            facade,
            initialLocation: '/plan/new',
            theme: EnsayoThemeLight().getTheme(),
            logicalSize: Size(width, 700),
          );

          for (final hint in [
            es.plan.form.titleHint,
            es.plan.form.composerHint,
          ]) {
            final p = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(hint),
                matching: find.byType(RichText),
              ),
            );
            expect(p.didExceedMaxLines, isFalse, reason: hint);
          }
        },
      );
    }

    testWidgets(
      'an over-long title error shows in full at 320 pt, text ×1.3',
      // 5.F1 (fixed): the error used to clip to one line.
      (tester) async {
        final es = (await tester.runAsync(() => AppLocale.es.build()))!;
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
        addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpPlanApp(
          tester,
          facade,
          initialLocation: '/plan/new',
          theme: EnsayoThemeLight().getTheme(),
          logicalSize: const Size(320, 568),
        );

        await tester.enterText(titleField, 'É' * 81);
        await tapVisible(tester, find.text(es.plan.form.save));

        final message = es.plan.validation.titleTooLong(max: 80);
        final p = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(message),
            matching: find.byType(RichText),
          ),
        );
        expect(p.didExceedMaxLines, isFalse);
        verifyNever(facade.savePiece(any));
      },
    );
  });
}

/// The bundled fonts, so widths match the device; the default test glyphs
/// are far wider than real text.
Future<void> loadBundledFonts() async {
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
}
