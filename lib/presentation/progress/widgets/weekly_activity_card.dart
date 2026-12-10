import 'package:ensayo/domain/progress/day_activity.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/progress/widgets/activity_bar.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Monday-to-Sunday minutes for the current week, today in amber.
class WeeklyActivityCard extends StatelessWidget {
  const WeeklyActivityCard({required this.week, super.key});

  /// Seven days, Monday first.
  final List<DayActivity> week;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final weekMax = week.fold(
      0,
      (max, day) => day.minutes > max ? day.minutes : max,
    );

    return Container(
      padding: const EdgeInsets.all(EnsayoSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(EnsayoRadius.extraLargeIncreased),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t.progress.recap.weeklyActivity,
                  style: text.titleMedium?.copyWith(color: colors.primary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: EnsayoSpacing.sm + EnsayoSpacing.xs,
                  vertical: EnsayoSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(EnsayoRadius.medium),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, size: 16, color: colors.primary),
                    const Gap(EnsayoSpacing.xs + 2),
                    Text(
                      t.progress.recap.thisWeek,
                      style: text.labelLarge?.copyWith(color: colors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(EnsayoSpacing.lg),
          Row(
            children: [
              for (var i = 0; i < week.length; i++) ...[
                if (i > 0) const Gap(EnsayoSpacing.sm),
                Expanded(
                  child: ActivityBar(
                    key: ValueKey('progress-week-bar-${week[i].day.weekday}'),
                    day: week[i],
                    weekMax: weekMax,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
