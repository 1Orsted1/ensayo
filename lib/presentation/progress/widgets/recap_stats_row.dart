import 'package:ensayo/domain/progress/progress_recap.dart';
import 'package:ensayo/presentation/progress/widgets/flow_card.dart';
import 'package:ensayo/presentation/progress/widgets/total_time_card.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Total time beside the session flow, or total time alone when no piece
/// has a mood.
class RecapStatsRow extends StatelessWidget {
  const RecapStatsRow({required this.recap, super.key});

  final ProgressRecap recap;

  @override
  Widget build(BuildContext context) {
    final total = TotalTimeCard(
      minutes: recap.totalMinutes,
      goalMinutes: recap.goalMinutes,
      aboveAveragePercent: recap.aboveAveragePercent,
    );
    final flow = recap.flow;
    if (flow == null) return total;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: total),
          const Gap(EnsayoSpacing.sm + EnsayoSpacing.xs),
          Expanded(child: FlowCard(mood: flow)),
        ],
      ),
    );
  }
}
