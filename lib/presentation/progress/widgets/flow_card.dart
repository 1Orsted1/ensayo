import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/progress/widgets/mood_steps_bar.dart';
import 'package:ensayo/presentation/session/session_labels.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// The session's most common piece mood. The one amber card on Progress.
class FlowCard extends StatelessWidget {
  const FlowCard({required this.mood, super.key});

  final PieceMood mood;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final ink = colors.onTertiaryContainer;

    return Container(
      key: const ValueKey('progress-flow'),
      padding: const EdgeInsets.all(EnsayoSpacing.lg),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(EnsayoRadius.extraLargeIncreased),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.progress.recap.sessionFlow,
            style: text.labelLarge?.copyWith(color: ink),
          ),
          const Gap(EnsayoSpacing.sm),
          Icon(sessionMoodIcon(mood), size: 40, color: ink),
          const Spacer(),
          Text(
            sessionMoodLabel(t, mood),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.headlineSmall?.copyWith(color: ink),
          ),
          const Gap(EnsayoSpacing.sm),
          MoodStepsBar(mood: mood),
        ],
      ),
    );
  }
}
