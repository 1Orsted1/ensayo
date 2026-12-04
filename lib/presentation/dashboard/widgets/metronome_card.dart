import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Static preview: the metronome has no behavior yet, so nothing here acts.
class MetronomeCard extends StatelessWidget {
  const MetronomeCard({super.key});

  static const _bpm = 115;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final textStyle = context.textStyle;
    final colors = context.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EnsayoRadius.extraLargeIncreased),
      ),
      child: Padding(
        padding: const EdgeInsets.all(EnsayoSpacing.xxl),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(t.metronome.title, style: textStyle.titleSmall),
                ),
                Icon(Icons.timer_outlined, color: colors.onSurfaceVariant),
              ],
            ),
            const Gap(8),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$_bpm', style: textStyle.displayMedium),
                  TextSpan(
                    text: ' ${t.metronome.unit}',
                    style: textStyle.titleSmall!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Slider(value: .5, onChanged: (_) {}),
            const Gap(4),
            Row(
              children: [
                for (final (i, step) in const [
                  '−5',
                  '−1',
                  '+1',
                  '+5',
                ].indexed) ...[
                  if (i > 0) const Gap(8),
                  Expanded(
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: colors.secondaryContainer,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        step,
                        style: textStyle.titleMedium!.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
