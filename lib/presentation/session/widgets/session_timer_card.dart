import 'package:ensayo/application/metrics/metrics_cubit.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/widgets/scalloped_shape.dart';
import 'package:ensayo/presentation/session/widgets/elapsed_builder.dart';
import 'package:ensayo/presentation/session/widgets/streak_chip.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// The mint session hero: timer, progress line and the session's main action.
class SessionTimerCard extends StatelessWidget {
  const SessionTimerCard({
    required this.startedAt,
    required this.completedCount,
    required this.action,
    super.key,
  });

  final DateTime startedAt;
  final int completedCount;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final colors = context.colorScheme;
    final text = context.textStyle;
    final ink = colors.onPrimaryContainer;
    const round = Radius.circular(EnsayoRadius.hero);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: round,
        topRight: round,
        bottomLeft: round,
        bottomRight: Radius.circular(EnsayoRadius.large),
      ),
      child: ColoredBox(
        color: colors.primaryContainer,
        child: Stack(
          children: [
            Positioned(
              top: -36,
              right: -36,
              child: ExcludeSemantics(
                child: ScallopedShape(
                  size: 108,
                  color: colors.tertiaryFixedDim,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(EnsayoSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ScallopedShape(size: 18, color: ink),
                      const Gap(8),
                      Flexible(
                        child: Text(
                          t.session.inProgress.toUpperCase(),
                          style: text.labelSmall?.copyWith(
                            color: ink,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                  ElapsedBuilder(
                    since: startedAt,
                    builder: (context, elapsed) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _formatElapsed(elapsed),
                        key: const ValueKey('session-elapsed-time'),
                        style: text.displayMedium?.copyWith(color: ink),
                      ),
                    ),
                  ),
                  const Gap(4),
                  Wrap(
                    spacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.music_note_rounded, size: 18, color: ink),
                          const Gap(6),
                          Flexible(
                            child: Text(
                              t.session.piecesCompleted(
                                n: completedCount,
                                count: completedCount,
                              ),
                              style: text.labelLarge?.copyWith(color: ink),
                            ),
                          ),
                        ],
                      ),
                      BlocBuilder<MetricsCubit, MetricsState>(
                        buildWhen: (previous, current) =>
                            previous.streakDays != current.streakDays,
                        builder: (context, state) =>
                            StreakChip(days: state.streakDays),
                      ),
                    ],
                  ),
                  const Gap(16),
                  action,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatElapsed(Duration elapsed) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(elapsed.inHours)}:'
      '${twoDigits(elapsed.inMinutes.remainder(60))}:'
      '${twoDigits(elapsed.inSeconds.remainder(60))}';
}
