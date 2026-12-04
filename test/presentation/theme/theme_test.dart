import 'package:ensayo/presentation/theme/ensayo_theme_dark.dart';
import 'package:ensayo/presentation/theme/ensayo_theme_light.dart';
import 'package:ensayo/presentation/theme/extensions/custom_card_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _themes = {
  'light': EnsayoThemeLight().getTheme(),
  'dark': EnsayoThemeDark().getTheme(),
};

double _hue(Color c) => HSLColor.fromColor(c).hue;
double _lum(Color c) => c.computeLuminance();
// Near-white and near-black tints have unstable hues, so check that green
// leads the channels instead.
bool _greenish(Color c) => c.g > c.r && c.g >= c.b;
bool _yellowish(Color c) => _hue(c) >= 35 && _hue(c) <= 60;

Map<String, TextStyle?> _roles(TextTheme t) => {
  'displayLarge': t.displayLarge,
  'displayMedium': t.displayMedium,
  'displaySmall': t.displaySmall,
  'headlineLarge': t.headlineLarge,
  'headlineMedium': t.headlineMedium,
  'headlineSmall': t.headlineSmall,
  'bodyLarge': t.bodyLarge,
  'bodyMedium': t.bodyMedium,
  'bodySmall': t.bodySmall,
  'labelLarge': t.labelLarge,
  'labelMedium': t.labelMedium,
  'labelSmall': t.labelSmall,
};

void main() {
  test('light appearance uses green tonal surfaces, dark-green foregrounds '
      'and a restrained yellow accent', () {
    final s = _themes['light']!.colorScheme;

    expect(s.brightness, Brightness.light);
    expect(_lum(s.surface), greaterThan(0.85));
    expect(_greenish(s.surface), isTrue, reason: 'surface tone');
    expect(_greenish(s.surfaceContainer), isTrue, reason: 'container tone');
    expect(_lum(s.onSurface), lessThan(0.15));
    expect(_greenish(s.onSurface), isTrue, reason: 'foreground tone');
    expect(_greenish(s.primary), isTrue);
    expect(_lum(s.primary), lessThan(0.15), reason: 'dark-green actions');
    expect(_yellowish(s.tertiary), isTrue, reason: 'yellow accent');
    expect(_yellowish(s.tertiaryContainer), isTrue);
  });

  test('dark appearance uses dark surfaces, light foregrounds and mint '
      'accents', () {
    final s = _themes['dark']!.colorScheme;

    expect(s.brightness, Brightness.dark);
    expect(_lum(s.surface), lessThan(0.05));
    expect(_lum(s.onSurface), greaterThan(0.8));
    expect(_greenish(s.primary), isTrue, reason: 'mint accent hue');
    expect(_hue(s.primary), inInclusiveRange(140, 180));
    expect(_lum(s.primary), greaterThan(0.5), reason: 'mint is light');
    expect(_yellowish(s.tertiary), isTrue);
  });

  for (final MapEntry(key: mode, value: theme) in _themes.entries) {
    test('$mode: display/headline roles use Manrope and body/label roles '
        'use Inter', () {
      expect(theme.textTheme.displayLarge, isNotNull);
      _roles(theme.textTheme).forEach((role, style) {
        final expected =
            role.startsWith('display') || role.startsWith('headline')
            ? 'Manrope'
            : 'Inter';
        expect(style?.fontFamily, expected, reason: role);
      });
      // Text widgets with no explicit role fall back to the UI family.
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
      expect(theme.extension<CustomCardStyle>(), isNotNull);
    });

    testWidgets('$mode: a FilledButton renders the V2 filled styling', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: FilledButton(onPressed: () {}, child: const Text('Save')),
            ),
          ),
        ),
      );

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      final scheme = theme.colorScheme;
      expect(material.color, scheme.primary);
      expect(material.textStyle?.color, scheme.onPrimary);
      expect(material.textStyle?.fontFamily, 'Inter');
      expect(material.shape, isA<StadiumBorder>(), reason: 'V2 pill shape');
      expect(material.elevation, 0, reason: 'V2 keeps elevation minimal');
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(48),
      );
    });
  }
}
