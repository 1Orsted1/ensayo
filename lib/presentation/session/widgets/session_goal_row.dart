import 'package:ensayo/application/metrics/metrics_cubit.dart';
import 'package:ensayo/domain/metrics/metrics_load_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/daily_goal/daily_goal_form.dart';
import 'package:ensayo/presentation/session/widgets/elapsed_builder.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SessionGoalRow extends StatelessWidget {
  const SessionGoalRow({required this.startedAt, super.key});

  final DateTime startedAt;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocBuilder<MetricsCubit, MetricsState>(
      buildWhen: (previous, current) =>
          previous.loadStatus != current.loadStatus ||
          previous.todayMinutes != current.todayMinutes ||
          previous.goalMinutes != current.goalMinutes,
      builder: (context, state) {
        return ElapsedBuilder(
          since: startedAt,
          builder: (context, elapsed) {
            final minutes = state.todayMinutes + elapsed.inMinutes;
            final progress = (minutes / state.goalMinutes).clamp(0.0, 1.0);
            return Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(EnsayoRadius.extraLarge),
              ),
              child: InkWell(
                onTap: state.loadStatus == MetricsLoadStatus.loaded
                    ? () => DailyGoalForm.show(context)
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: EnsayoSpacing.lg,
                    vertical: EnsayoSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.dailyGoal.title,
                              style: context.textStyle.titleSmall,
                            ),
                          ),
                          Text(
                            '$minutes ${t.dailyGoal.remaining(goal: state.goalMinutes)}',
                            style: context.textStyle.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: progress),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
