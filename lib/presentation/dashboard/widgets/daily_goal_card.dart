import 'package:ensayo/application/metrics/metrics_cubit.dart';
import 'package:ensayo/domain/metrics/metrics_load_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/daily_goal/daily_goal_form.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final textStyle = context.textStyle;
    final colors = context.colorScheme;
    final ink = colors.onPrimaryContainer;

    return BlocBuilder<MetricsCubit, MetricsState>(
      buildWhen: (previous, current) =>
          previous.loadStatus != current.loadStatus ||
          previous.todayMinutes != current.todayMinutes ||
          previous.goalMinutes != current.goalMinutes,
      builder: (context, state) {
        final isLoading = state.loadStatus == MetricsLoadStatus.loading;
        final hasFailed = state.loadStatus == MetricsLoadStatus.failure;
        final progress = (state.todayMinutes / state.goalMinutes).clamp(
          0.0,
          1.0,
        );
        return Card(
          margin: EdgeInsets.zero,
          color: colors.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              EnsayoRadius.extraLargeIncreased,
            ),
          ),
          child: InkWell(
            onTap: state.loadStatus == MetricsLoadStatus.loaded
                ? () => DailyGoalForm.show(context)
                : null,
            child: Padding(
              padding: const EdgeInsets.all(EnsayoSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasFailed)
                    SizedBox.square(
                      dimension: 52,
                      child: Icon(
                        Icons.cloud_off_rounded,
                        color: ink,
                        size: 28,
                      ),
                    )
                  else
                    SizedBox.square(
                      dimension: 52,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: CircularProgressIndicator(
                          value: isLoading ? null : progress,
                          strokeWidth: 6,
                          color: ink,
                          backgroundColor: colors.surface.withValues(
                            alpha: 0.5,
                          ),
                          semanticsLabel: t.dailyGoal.title,
                        ),
                      ),
                    ),
                  const Gap(12),
                  // A failed read says so instead of showing a fake 0.
                  if (hasFailed)
                    Text(
                      t.dailyGoal.loadFailure,
                      style: textStyle.bodyMedium!.copyWith(color: ink),
                    )
                  else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${state.todayMinutes}',
                            style: textStyle.displaySmall!.copyWith(color: ink),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            t.dailyGoal.remaining(goal: state.goalMinutes),
                            style: textStyle.titleMedium!.copyWith(color: ink),
                          ),
                        ],
                      ),
                    ),
                  const Gap(4),
                  Text(
                    hasFailed
                        ? t.dailyGoal.title
                        : t.dailyGoal.progress(
                            percent: (progress * 100).round(),
                          ),
                    style: textStyle.bodySmall!.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
