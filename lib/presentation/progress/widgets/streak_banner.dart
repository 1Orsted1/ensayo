import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/widgets/scalloped_shape.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// The Home streak, here in a forest banner with an amber badge.
class StreakBanner extends StatelessWidget {
  const StreakBanner({required this.days, super.key});

  final int days;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;

    return Container(
      key: const ValueKey('progress-streak'),
      padding: const EdgeInsets.all(EnsayoSpacing.lg),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(EnsayoRadius.extraLargeIncreased),
      ),
      child: Row(
        children: [
          ScallopedShape(
            size: 64,
            color: colors.tertiaryContainer,
            child: Icon(
              Icons.celebration_rounded,
              color: colors.onTertiaryContainer,
              size: 28,
            ),
          ),
          const Gap(EnsayoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.progress.recap.currentStreak,
                  style: text.labelMedium?.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.75),
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  '$days ${t.practiceStreak.unit(n: days)}',
                  style: text.headlineMedium?.copyWith(color: colors.onPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
