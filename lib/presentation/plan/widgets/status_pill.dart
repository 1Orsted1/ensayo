import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.color});
  final String label;

  /// Text and outline color; defaults to the on-surface ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colorScheme.onSurface;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: ink.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(EnsayoRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label.toUpperCase(),
          style: context.textStyle.labelSmall?.copyWith(color: ink),
        ),
      ),
    );
  }
}
