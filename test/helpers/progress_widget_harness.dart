import 'package:ensayo/presentation/progress/progress_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder textInside(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

Finder get progressScrollable => find
    .descendant(
      of: find.byType(ProgressScreen),
      matching: find.byType(Scrollable),
    )
    .first;

ScrollPosition progressPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(progressScrollable).position;

/// Start at the top, then build lazy sliver children until the target appears.
Future<void> scrollProgressTo(WidgetTester tester, Finder target) async {
  progressPosition(tester).jumpTo(0);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(target, 200, scrollable: progressScrollable);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
