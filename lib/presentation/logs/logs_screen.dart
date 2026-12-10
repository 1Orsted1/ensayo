import 'package:ensayo/application/logs/logs_bloc.dart';
import 'package:ensayo/domain/logs/logs_load_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/logs/widgets/session_log_tile.dart';
import 'package:ensayo/presentation/plan/widgets/load_failure_view.dart';
import 'package:ensayo/presentation/plan/widgets/muted_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The finished-session list, as sliver content for the Progress page's
/// `CustomScrollView`. Place it inside a scroll view, never on its own.
class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key, this.onDetailClosed});

  /// Called after an opened detail is closed, so the host can refresh data
  /// that the detail may have changed (a piece's mood, for example).
  final VoidCallback? onDetailClosed;

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  /// Ignores a second tap while a detail is open, so a double tap can't
  /// stack two copies of it.
  bool _opening = false;

  Future<void> _open(int sessionId) async {
    if (_opening) return;
    _opening = true;
    await context.push('/logs/$sessionId');
    _opening = false;
    widget.onDetailClosed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    // Embedded content: ProgressScreen owns the Scaffold, app bar and
    // scroll view. Loading, failure and empty stay boxes (no
    // SliverFillRemaining), so content above doesn't skew their size.
    return BlocBuilder<LogsBloc, LogsState>(
      builder: (context, state) {
        switch (state.loadStatus) {
          case LogsLoadStatus.loading:
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          case LogsLoadStatus.failure:
            return SliverToBoxAdapter(
              child: LoadFailureView(
                message: t.logs.loadFailure,
                retryLabel: t.logs.retry,
                onRetry: () =>
                    context.read<LogsBloc>().add(const LogsEvent.started()),
              ),
            );
          case LogsLoadStatus.loaded:
            if (state.sessions.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(child: MutedMessage(t.logs.empty)),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.separated(
                itemCount: state.sessions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final summary = state.sessions[index];
                  return SessionLogTile(
                    summary: summary,
                    onTap: () => _open(summary.id),
                  );
                },
              ),
            );
        }
      },
    );
  }
}
