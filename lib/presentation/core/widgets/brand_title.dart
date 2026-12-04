import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// The Ensayo wordmark used as the app bar title on the main tabs.
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.graphic_eq_rounded, color: context.colorScheme.primary),
        const Gap(12),
        // Shrinks rather than truncates the wordmark in tight app bars
        // (e.g. beside "EN VIVO" at 320 pt with large text).
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(context.t.home.title),
          ),
        ),
      ],
    );
  }
}
