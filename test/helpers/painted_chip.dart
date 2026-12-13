import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The fill [chip] paints once settled. Read from its [Ink], because the
/// theme's chip `color` can override the chip's own color properties.
Color paintedChipFill(WidgetTester tester, Finder chip) {
  final ink = tester.widget<Ink>(
    find.descendant(of: chip, matching: find.byType(Ink)),
  );
  return (ink.decoration! as ShapeDecoration).color!;
}

Color chipLabelColor(WidgetTester tester, Finder chip, String label) =>
    _glyphColor(tester, find.descendant(of: chip, matching: find.text(label)));

Color chipIconColor(WidgetTester tester, Finder chip) => _glyphColor(
  tester,
  find.descendant(
    of: find.descendant(of: chip, matching: find.byType(Icon)),
    matching: find.byType(RichText),
  ),
);

Color _glyphColor(WidgetTester tester, Finder glyphs) =>
    tester.renderObject<RenderParagraph>(glyphs).text.style!.color!;

/// WCAG contrast ratio, 1 to 21.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}
