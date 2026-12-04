import 'package:ensayo/application/metrics/metrics_cubit.dart';
import 'package:ensayo/domain/metrics/metrics_load_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/widgets/scalloped_shape.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// Amber stats tile: the streak is the one Home number that gets the
/// highlight color.
class PracticeStreak extends StatelessWidget {
  const PracticeStreak({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyle = context.textStyle;
    final colors = context.colorScheme;
    final ink = colors.onTertiaryContainer;
    final t = context.t;

    return BlocBuilder<MetricsCubit, MetricsState>(
      buildWhen: (previous, current) =>
          previous.loadStatus != current.loadStatus ||
          previous.streakDays != current.streakDays,
      builder: (context, state) {
        final isLoading = state.loadStatus == MetricsLoadStatus.loading;
        final hasFailed = state.loadStatus == MetricsLoadStatus.failure;
        return Card(
          margin: EdgeInsets.zero,
          color: colors.tertiaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              EnsayoRadius.extraLargeIncreased,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(EnsayoSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScallopedShape(
                  size: 52,
                  color: ink,
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    color: colors.tertiaryContainer,
                    size: 24,
                  ),
                ),
                const Gap(12),
                if (isLoading)
                  const SizedBox.square(
                    dimension: 44,
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  )
                else if (hasFailed)
                  Text(
                    t.practiceStreak.loadFailure,
                    style: textStyle.bodyMedium!.copyWith(color: ink),
                  )
                else
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${state.streakDays}',
                          style: textStyle.displaySmall!.copyWith(color: ink),
                        ),
                        TextSpan(
                          text:
                              ' ${t.practiceStreak.unit(n: state.streakDays)}',
                          style: textStyle.titleMedium!.copyWith(color: ink),
                        ),
                      ],
                    ),
                  ),
                const Gap(4),
                Text(
                  t.practiceStreak.title,
                  style: textStyle.bodySmall!.copyWith(color: ink),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
