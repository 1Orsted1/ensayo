import 'package:ensayo/application/session/session_bloc.dart';
import 'package:ensayo/domain/session/session_failure.dart';
import 'package:ensayo/domain/session/session_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/session/piece_log_form.dart';
import 'package:ensayo/presentation/session/session_labels.dart';
import 'package:ensayo/presentation/session/widgets/discard_session_dialog.dart';
import 'package:ensayo/presentation/session/widgets/finish_session_button.dart';
import 'package:ensayo/presentation/session/widgets/free_practice_message.dart';
import 'package:ensayo/presentation/session/widgets/idle_session_view.dart';
import 'package:ensayo/presentation/session/widgets/leave_session_sheet.dart';
import 'package:ensayo/presentation/session/widgets/live_pill.dart';
import 'package:ensayo/presentation/session/widgets/queue_done_message.dart';
import 'package:ensayo/presentation/session/widgets/session_goal_row.dart';
import 'package:ensayo/presentation/session/widgets/session_timer_card.dart';
import 'package:ensayo/presentation/core/widgets/brand_title.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ActiveSessionScreen extends StatelessWidget {
  const ActiveSessionScreen({super.key});

  Future<void> _leave(BuildContext context) async {
    final action = await LeaveSessionSheet.show(context);
    if (!context.mounted || action == null) return;
    switch (action) {
      case LeaveSessionAction.finish:
        context.read<SessionBloc>().add(const SessionEvent.finishRequested());
      case LeaveSessionAction.discard:
        final confirmed = await DiscardSessionDialog.show(context);
        if (!context.mounted || !confirmed) return;
        context.read<SessionBloc>().add(const SessionEvent.discardRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocConsumer<SessionBloc, SessionState>(
      // The tab shell owns start failures and the return to Home.
      listenWhen: (previous, current) =>
          previous.failure != current.failure &&
          current.failure != null &&
          current.failure != SessionFailure.start,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(sessionFailureMessage(t, state.failure!))),
        );
      },
      builder: (context, state) {
        final session = state.session;
        if (session == null || state.status != SessionStatus.active) {
          return IdleSessionView(starting: state.status != SessionStatus.idle);
        }
        // Only a running session asks before leaving.
        return PopScope<void>(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _leave(context);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                key: const ValueKey('close-session-button'),
                onPressed: () => _leave(context),
                icon: const Icon(Icons.close),
                tooltip: t.session.close,
              ),
              title: const BrandTitle(),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(child: LivePill()),
                ),
              ],
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Finish lives in the hero, clear of failure
                  // snackbars at the bottom of the screen.
                  SessionTimerCard(
                    startedAt: session.startedAt,
                    completedCount: session.completedCount,
                    action: const FinishSessionButton(),
                  ),
                  const SizedBox(height: 12),
                  SessionGoalRow(startedAt: session.startedAt),
                  const SizedBox(height: 28),
                  if (state.currentPiece != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        t.session.activeLogger,
                        style: context.textStyle.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          EnsayoRadius.extraLargeIncreased,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(EnsayoSpacing.lg),
                        child: PieceLogForm(),
                      ),
                    ),
                  ] else if (state.isQueueDone)
                    const QueueDoneMessage()
                  else
                    const FreePracticeMessage(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
