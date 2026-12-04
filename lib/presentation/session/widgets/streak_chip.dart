import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';

/// Inline streak on the mint session hero, so it borrows the hero's ink.
class StreakChip extends StatelessWidget {
  const StreakChip({required this.days, super.key});

  final int days;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final ink = context.colorScheme.onPrimaryContainer;
    // Sits bare on the hero: no app chip outline, and no canvas fill (the
    // chip's base Material paints canvasColor).
    return Theme(
      data: Theme.of(context).copyWith(
        chipTheme: const ChipThemeData(),
        canvasColor: Colors.transparent,
      ),
      child: Chip(
        avatar: Icon(
          Icons.local_fire_department_outlined,
          size: 18,
          color: ink,
        ),
        label: Text(t.practiceStreak.days(n: days, count: days)),
        labelStyle: context.textStyle.labelLarge?.copyWith(color: ink),
        backgroundColor: Colors.transparent,
        side: BorderSide.none,
        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsetsDirectional.only(start: 2, end: 4),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
