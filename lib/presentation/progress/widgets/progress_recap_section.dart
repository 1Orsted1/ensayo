import 'package:ensayo/application/progress/progress_bloc.dart';
import 'package:ensayo/domain/progress/progress_load_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/widgets/load_failure_view.dart';
import 'package:ensayo/presentation/progress/widgets/focus_areas_section.dart';
import 'package:ensayo/presentation/progress/widgets/recap_header.dart';
import 'package:ensayo/presentation/progress/widgets/recap_stats_row.dart';
import 'package:ensayo/presentation/progress/widgets/streak_banner.dart';
import 'package:ensayo/presentation/progress/widgets/weekly_activity_card.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

/// The recap of the latest finished session, as sliver content for the
/// Progress page. Hidden when no session has finished yet.
class ProgressRecapSection extends StatelessWidget {
  const ProgressRecapSection({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocBuilder<ProgressBloc, ProgressState>(
      builder: (context, state) {
        final recap = state.recap;
        if (state.loadStatus == ProgressLoadStatus.failure) {
          return SliverToBoxAdapter(
            child: LoadFailureView(
              key: const ValueKey('progress-recap-failure'),
              message: t.progress.recap.loadFailure,
              retryLabel: t.logs.retry,
              onRetry: () => context.read<ProgressBloc>().add(
                const ProgressEvent.started(),
              ),
            ),
          );
        }
        if (recap == null) {
          // A refresh keeps the old recap on screen, so the spinner only
          // shows before the first recap arrives.
          final isLoading = state.loadStatus != ProgressLoadStatus.loaded;
          return SliverToBoxAdapter(
            child: isLoading
                ? const Padding(
                    padding: EdgeInsets.all(EnsayoSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : const SizedBox.shrink(),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            EnsayoSpacing.md,
            EnsayoSpacing.md,
            EnsayoSpacing.md,
            0,
          ),
          sliver: SliverList.list(
            key: const ValueKey('progress-recap'),
            children: [
              RecapHeader(startedAt: recap.startedAt),
              const Gap(EnsayoSpacing.md),
              StreakBanner(days: recap.streakDays),
              const Gap(EnsayoSpacing.sm + EnsayoSpacing.xs),
              RecapStatsRow(recap: recap),
              const Gap(EnsayoSpacing.xl),
              FocusAreasSection(areas: recap.focusAreas),
              const Gap(EnsayoSpacing.xl),
              WeeklyActivityCard(week: recap.week),
            ],
          ),
        );
      },
    );
  }
}
