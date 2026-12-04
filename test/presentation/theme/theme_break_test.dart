import 'dart:io';
import 'dart:math' as math;

import 'package:ensayo/domain/theme/i_personalized_theme.dart';
import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/injection.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_dark.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_light.dart';
import 'package:ensayo/presentation/theme/extensions/custom_card_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' show Environment;

final _themes = {
  'light': EnsayoThemeLight().getTheme(),
  'dark': EnsayoThemeDark().getTheme(),
};

Future<void> _pump(WidgetTester tester, ThemeData theme, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    );

Material _buttonMaterial(WidgetTester tester, Finder button) =>
    tester.widget<Material>(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );

TextStyle? _labelStyle(WidgetTester tester, Finder of, String text) => tester
    .widget<RichText>(
      find.descendant(
        of: of,
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == text,
        ),
      ),
    )
    .text
    .style;

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Declared `family -> {weight: asset}` pairs under `flutter: fonts:`.
Map<String, Map<int, String>> _declaredFonts() {
  final lines = File('pubspec.yaml').readAsLinesSync();
  final fonts = <String, Map<int, String>>{};
  String? family;
  String? asset;
  for (final line in lines) {
    final f = RegExp(r'^\s*- family:\s*(\S+)').firstMatch(line);
    final a = RegExp(r'^\s*- asset:\s*(\S+)').firstMatch(line);
    final w = RegExp(r'^\s*weight:\s*(\d+)').firstMatch(line);
    if (f != null) {
      family = f.group(1);
      fonts[family!] = {};
    } else if (a != null && family != null) {
      asset = a.group(1);
      fonts[family]![400] ??= asset!;
    } else if (w != null && family != null && asset != null) {
      fonts[family]!.removeWhere((_, v) => v == asset);
      fonts[family]![int.parse(w.group(1)!)] = asset;
    }
  }
  return fonts;
}

void main() {
  for (final MapEntry(key: mode, value: theme) in _themes.entries) {
    group(mode, () {
      testWidgets('disabled and busy filled buttons stay visibly unavailable', (
        tester,
      ) async {
        await _pump(
          tester,
          theme,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                key: const ValueKey('enabled'),
                onPressed: () {},
                child: const Text('Save'),
              ),
              const FilledButton(
                key: ValueKey('disabled'),
                onPressed: null,
                child: Text('Save'),
              ),
              // A save in progress: the action is withdrawn and shows a spinner.
              FilledButton.icon(
                key: const ValueKey('busy'),
                onPressed: null,
                icon: const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                label: const Text('Saving'),
              ),
            ],
          ),
        );

        final enabled = _buttonMaterial(
          tester,
          find.byKey(const ValueKey('enabled')),
        );
        for (final key in ['disabled', 'busy']) {
          final m = _buttonMaterial(tester, find.byKey(ValueKey(key)));
          expect(m.color, isNot(enabled.color), reason: '$key fill');
          expect(
            m.textStyle?.color,
            isNot(enabled.textStyle?.color),
            reason: '$key label',
          );
          expect(
            m.textStyle!.color!.a,
            lessThan(0.5),
            reason: '$key label should read as muted',
          );
          expect(m.shape, enabled.shape, reason: 'state keeps the V2 shape');
        }
      });

      testWidgets('selected and unselected chips differ while labels keep '
          'the Inter family', (tester) async {
        await _pump(
          tester,
          theme,
          Wrap(
            children: [
              ChoiceChip(
                label: const Text('On'),
                selected: true,
                onSelected: (_) {},
              ),
              ChoiceChip(
                label: const Text('Off'),
                selected: false,
                onSelected: (_) {},
              ),
              FilterChip(
                label: const Text('FOn'),
                selected: true,
                onSelected: (_) {},
              ),
              FilterChip(
                label: const Text('FOff'),
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
        );

        final chipColor = theme.chipTheme.color!;
        expect(
          chipColor.resolve({WidgetState.selected}),
          isNot(chipColor.resolve({})),
          reason: 'selected fill must differ',
        );

        final styles = {
          for (final (type, label) in [
            (ChoiceChip, 'On'),
            (ChoiceChip, 'Off'),
            (FilterChip, 'FOn'),
            (FilterChip, 'FOff'),
          ])
            label: _labelStyle(tester, find.byType(type), label),
        };
        styles.forEach((label, style) {
          expect(style?.fontFamily, 'Inter', reason: '$label chip label');
        });
      });

      testWidgets(
        'a selected FilterChip label stays Inter and readable on its fill',
        (tester) async {
          await _pump(
            tester,
            theme,
            Wrap(
              children: [
                FilterChip(
                  label: const Text('FOn'),
                  selected: true,
                  onSelected: (_) {},
                ),
                FilterChip(
                  label: const Text('FOff'),
                  selected: false,
                  onSelected: (_) {},
                ),
              ],
            ),
          );

          final on = _labelStyle(tester, find.byType(FilterChip), 'FOn');
          final off = _labelStyle(tester, find.byType(FilterChip), 'FOff');
          expect(on?.fontFamily, 'Inter');
          expect(off?.fontFamily, 'Inter');
          // Selection shows through the fill and checkmark; the label must
          // stay readable on the selected fill (fixed in 1.F2).
          expect(
            _contrast(on!.color!, theme.colorScheme.secondaryContainer),
            greaterThanOrEqualTo(4.5),
          );
        },
      );

      testWidgets('a focused field and an errored field show different '
          'visible borders', (tester) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        final scheme = theme.colorScheme;
        final errorText = ValueNotifier<String?>(null);
        addTearDown(errorText.dispose);

        await _pump(
          tester,
          theme,
          ValueListenableBuilder<String?>(
            valueListenable: errorText,
            builder: (_, error, _) => TextField(
              focusNode: focus,
              decoration: InputDecoration(errorText: error),
            ),
          ),
        );
        final decorator = find.byType(InputDecorator);

        expect(decorator, paints..rrect(color: scheme.outline));

        focus.requestFocus();
        await tester.pumpAndSettle();
        expect(decorator, paints..rrect(color: scheme.primary, strokeWidth: 2));

        // Submitting an invalid value marks the field while it keeps focus.
        errorText.value = 'Required';
        await tester.pumpAndSettle();
        expect(decorator, paints..rrect(color: scheme.error, strokeWidth: 2));
        expect(find.text('Required'), findsOneWidget);
        expect(_labelStyle(tester, decorator, 'Required')?.color, scheme.error);

        focus.unfocus();
        await tester.pumpAndSettle();
        expect(decorator, paints..rrect(color: scheme.error));
        expect(scheme.error, isNot(scheme.primary));
      });

      test('text contrast on the base surface meets WCAG AA', () {
        final s = theme.colorScheme;
        expect(_contrast(s.onSurface, s.surface), greaterThanOrEqualTo(4.5));
        expect(_contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
        expect(_contrast(s.error, s.surface), greaterThanOrEqualTo(4.5));
      });

      test('secondary text (onSurfaceVariant) meets WCAG AA on surface', () {
        final s = theme.colorScheme;
        expect(
          _contrast(s.onSurfaceVariant, s.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
    });
  }

  group('theme registration', () {
    setUp(() => configureDependencies(environment: Environment.test));
    tearDown(() => GetIt.instance.reset());

    test('every SelectedTheme resolves a theme of the matching brightness', () {
      for (final selected in SelectedTheme.values) {
        final theme = GetIt.instance<IPersonalizedTheme>(
          instanceName: selected.value,
        ).getTheme();
        expect(
          theme.brightness,
          selected == SelectedTheme.dark ? Brightness.dark : Brightness.light,
          reason: selected.value,
        );
      }
    });
  });

  test('light and dark configure the same component themes and shapes', () {
    Map<String, Object?> structure(ThemeData t) => {
      'filledButton': t.filledButtonTheme.style?.shape,
      'elevatedButton': t.elevatedButtonTheme.style?.shape,
      'outlinedButton': t.outlinedButtonTheme.style?.shape,
      'textButton': t.textButtonTheme.style?.shape,
      'iconButton': t.iconButtonTheme.style?.shape,
      'fab': t.floatingActionButtonTheme.shape,
      'input':
          (t.inputDecorationTheme.border as OutlineInputBorder?)?.borderRadius,
      'chip': t.chipTheme.shape,
      'card': t.cardTheme.shape,
      'navigationBar': t.navigationBarTheme.indicatorShape,
      'dialog': t.dialogTheme.shape,
      'bottomSheet': t.bottomSheetTheme.shape,
      'slider': t.sliderTheme.activeTrackColor != null,
      'progress': t.progressIndicatorTheme.color != null,
      'switch': t.switchTheme.trackColor != null,
      'checkbox': t.checkboxTheme.shape,
      'listTile': t.listTileTheme.contentPadding,
      'divider': t.dividerTheme.thickness,
      'snackBar': t.snackBarTheme.shape,
      'heroRadius': t.extension<CustomCardStyle>()?.borderRadius,
      'heroPadding': t.extension<CustomCardStyle>()?.padding,
    };

    final light = structure(_themes['light']!);
    final dark = structure(_themes['dark']!);
    light.forEach((name, value) {
      expect(value, allOf(isNotNull, isNot(false)), reason: 'light $name');
      expect(dark[name], value, reason: 'dark $name drifted from light');
    });

    // Typography must not drift either: same family, size and weight per role.
    String typeScale(TextTheme t) => [
      for (final s in [
        t.displayLarge,
        t.displayMedium,
        t.displaySmall,
        t.headlineLarge,
        t.headlineMedium,
        t.headlineSmall,
        t.titleLarge,
        t.titleMedium,
        t.titleSmall,
        t.bodyLarge,
        t.bodyMedium,
        t.bodySmall,
        t.labelLarge,
        t.labelMedium,
        t.labelSmall,
      ])
        '${s?.fontFamily}/${s?.fontSize}/${s?.fontWeight}',
    ].join(',');
    expect(
      typeScale(_themes['dark']!.textTheme),
      typeScale(_themes['light']!.textTheme),
    );
  });

  test('every font family and weight the themes use is bundled locally', () {
    final declared = _declaredFonts();
    expect(declared.keys, containsAll(['Inter', 'Manrope']));

    // No runtime font package that could fetch fonts over the network.
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('google_fonts')),
    );

    for (final assets in declared.values) {
      for (final path in assets.values) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: '$path is missing');
        final magic = file.openSync()..setPositionSync(0);
        final head = magic.readSync(4);
        magic.closeSync();
        expect(
          head,
          anyOf(
            equals([0, 1, 0, 0]),
            equals('OTTO'.codeUnits),
            equals('true'.codeUnits),
          ),
          reason: '$path is not a TrueType/OpenType font',
        );
      }
    }

    // A role asking for an unbundled weight would be synthesized or fall back.
    for (final MapEntry(key: mode, value: theme) in _themes.entries) {
      final t = theme.textTheme;
      for (final s in [
        t.displayLarge,
        t.displayMedium,
        t.displaySmall,
        t.headlineLarge,
        t.headlineMedium,
        t.headlineSmall,
        t.titleLarge,
        t.titleMedium,
        t.titleSmall,
        t.bodyLarge,
        t.bodyMedium,
        t.bodySmall,
        t.labelLarge,
        t.labelMedium,
        t.labelSmall,
        theme.chipTheme.labelStyle,
        theme.chipTheme.secondaryLabelStyle,
        theme.extension<CustomCardStyle>()!.titleStyle,
      ]) {
        final weight = (s!.fontWeight ?? FontWeight.w400).value;
        expect(
          declared[s.fontFamily]?.keys,
          contains(weight),
          reason: '$mode ${s.fontFamily} w$weight is not bundled',
        );
      }
    }
  });
}
