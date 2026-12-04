import 'package:ensayo/presentation/core/widgets/scalloped_shape.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class QuickStartCard extends StatelessWidget {
  const QuickStartCard({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onStart,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final style = context.customCardStyle;
    final colors = context.colorScheme;

    return ClipRRect(
      borderRadius: style.borderRadius,
      child: ColoredBox(
        color: style.backgroundColor,
        child: Stack(
          children: [
            Positioned(
              top: -38,
              right: -38,
              child: ExcludeSemantics(
                child: ScallopedShape(
                  size: 112,
                  color: colors.tertiaryFixedDim,
                ),
              ),
            ),
            Padding(
              padding: style.padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow,
                    style: context.textStyle.labelSmall!.copyWith(
                      color: colors.primaryContainer,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const Gap(10),
                  Text(title, style: style.titleStyle),
                  const Gap(10),
                  Text(subtitle, style: style.subtitleStyle),
                  const Gap(24),
                  OutlinedButton(
                    onPressed: onStart,
                    style: style.buttonStyle,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 28),
                        const Gap(10),
                        Flexible(child: Text(buttonLabel)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
