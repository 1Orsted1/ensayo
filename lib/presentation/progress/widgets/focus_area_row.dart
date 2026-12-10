import 'package:ensayo/domain/progress/focus_area.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// One piece: its title, last tempo if logged, and its minutes.
class FocusAreaRow extends StatelessWidget {
  const FocusAreaRow({required this.area, super.key});

  final FocusArea area;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final bpm = area.tempoBpm;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: EnsayoSpacing.lg,
        vertical: EnsayoSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(EnsayoRadius.largeIncreased),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  area.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(color: colors.primary),
                ),
                if (bpm != null)
                  Text(
                    t.progress.recap.tempo(bpm: bpm),
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const Gap(EnsayoSpacing.sm + EnsayoSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: EnsayoSpacing.sm + EnsayoSpacing.xs,
              vertical: EnsayoSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(EnsayoRadius.full),
            ),
            child: Text(
              '${area.minutes} ${t.logs.minutes}',
              style: text.titleSmall?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
