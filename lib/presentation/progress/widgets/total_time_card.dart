import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/progress/widgets/above_average_chip.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// The latest session's minutes against the daily goal.
class TotalTimeCard extends StatelessWidget {
  const TotalTimeCard({
    required this.minutes,
    required this.goalMinutes,
    this.aboveAveragePercent,
    super.key,
  });

  final int minutes;
  final int goalMinutes;
  final int? aboveAveragePercent;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final percent = aboveAveragePercent;

    return Container(
      padding: const EdgeInsets.all(EnsayoSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(EnsayoRadius.extraLargeIncreased),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.progress.recap.totalTime,
            style: text.labelLarge?.copyWith(color: colors.onSurfaceVariant),
          ),
          const Gap(EnsayoSpacing.sm),
          Text.rich(
            key: const ValueKey('progress-total-minutes'),
            TextSpan(
              children: [
                TextSpan(
                  text: '$minutes',
                  style: text.displaySmall?.copyWith(color: colors.primary),
                ),
                TextSpan(
                  text: ' ${t.logs.minutes}',
                  style: text.titleSmall?.copyWith(color: colors.primary),
                ),
              ],
            ),
          ),
          if (percent != null) ...[
            const Gap(EnsayoSpacing.sm),
            AboveAverageChip(percent: percent),
          ],
          const Gap(EnsayoSpacing.sm),
          Text(
            t.progress.recap.target(minutes: goalMinutes),
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
