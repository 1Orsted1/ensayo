import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';

/// Five rounded steps filled up to the mood's position. Decorative: the
/// mood's name is already read out next to it.
class MoodStepsBar extends StatelessWidget {
  const MoodStepsBar({required this.mood, super.key});

  final PieceMood mood;

  static const steps = 5;

  @override
  Widget build(BuildContext context) {
    final ink = context.colorScheme.onTertiaryContainer;
    final filled = mood.index + 1;

    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < steps; i++) ...[
            if (i > 0) const SizedBox(width: EnsayoSpacing.xs),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i < filled ? ink : ink.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(EnsayoRadius.full),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
