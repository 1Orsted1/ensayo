import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// "+N% vs avg", shown only when the session beat the earlier average.
class AboveAverageChip extends StatelessWidget {
  const AboveAverageChip({required this.percent, super.key});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyle;
    final colors = context.colorScheme;

    return Container(
      key: const ValueKey('progress-above-average'),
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
          Flexible(
            child: Text(
              context.t.progress.recap.aboveAverage(percent: percent),
              style: text.labelLarge?.copyWith(color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
