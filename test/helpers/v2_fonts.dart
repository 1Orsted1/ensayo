import 'package:flutter/services.dart';

/// Registers the bundled V2 fonts so layout tests measure real glyphs; the
/// default test font's square glyphs are far wider than real text.
Future<void> loadV2Fonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }

  await load('Inter', [
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'])
      'inter/Inter-$weight.ttf',
  ]);
  await load('Manrope', [
    'manrope/Manrope-Bold.ttf',
    'manrope/Manrope-ExtraBold.ttf',
  ]);
}
