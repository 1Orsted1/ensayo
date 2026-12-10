import 'package:ensayo/domain/progress/day_activity.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// One day's bar: an empty track, filled in proportion to the week's
/// highest day. Screen readers hear the full date and the minutes.
class ActivityBar extends StatelessWidget {
  const ActivityBar({required this.day, required this.weekMax, super.key});

  final DayActivity day;
  final int weekMax;

  static const trackHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final material = MaterialLocalizations.of(context);
    final fill = weekMax == 0 ? 0.0 : day.minutes / weekMax;
    final radius = BorderRadius.circular(EnsayoRadius.large);

    // container: each day is its own screen-reader stop, not merged with the
    // chart heading and the other days.
    return Semantics(
      container: true,
      label: t.progress.recap.dayMinutes(
        day: material.formatFullDate(day.day),
        minutes: day.minutes,
      ),
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            height: trackHeight,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: radius,
            ),
            child: FractionallySizedBox(
              heightFactor: fill.clamp(0.0, 1.0),
              widthFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  // The theme's amber for decorative highlights, the same in
                  // both modes.
                  color: day.isToday
                      ? colors.tertiaryFixedDim
                      : colors.primaryContainer,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
          const Gap(EnsayoSpacing.sm),
          Text(
            material.narrowWeekdays[day.day.weekday % 7],
            style: text.labelMedium?.copyWith(
              color: day.isToday ? colors.onSurface : colors.onSurfaceVariant,
              fontWeight: day.isToday ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    );
  }
}
