import 'package:ensayo/application/logs/session_log_detail_bloc.dart';
import 'package:ensayo/domain/logs/session_log_detail_load_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/logs/piece_mood_form.dart';
import 'package:ensayo/presentation/logs/widgets/piece_log_detail_tile.dart';
import 'package:ensayo/presentation/logs/widgets/session_detail_header.dart';
import 'package:ensayo/presentation/logs/widgets/session_detail_unavailable.dart';
import 'package:ensayo/presentation/plan/widgets/load_failure_view.dart';
import 'package:ensayo/presentation/plan/widgets/muted_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Expects a route-scoped [SessionLogDetailBloc] that was already started.
class SessionLogDetailScreen extends StatelessWidget {
  const SessionLogDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.logs.detailTitle)),
      body: BlocBuilder<SessionLogDetailBloc, SessionLogDetailState>(
        buildWhen: (previous, current) =>
            previous.loadStatus != current.loadStatus ||
            previous.details != current.details,
        builder: (context, state) {
          final details = state.details;
          switch (state.loadStatus) {
            case SessionLogDetailLoadStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case SessionLogDetailLoadStatus.failure:
              return LoadFailureView(
                key: const ValueKey('session-detail-load-failure'),
                message: t.logs.detailLoadFailure,
                retryLabel: t.logs.retry,
                onRetry: () {
                  final id = state.sessionId;
                  if (id == null) return;
                  context.read<SessionLogDetailBloc>().add(
                    SessionLogDetailEvent.started(id),
                  );
                },
              );
            case SessionLogDetailLoadStatus.notFound:
              return const SessionDetailUnavailable();
            case SessionLogDetailLoadStatus.loaded:
              if (details == null) return const SessionDetailUnavailable();
              final logs = details.logs;
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                // The header, then either the logs or the empty message.
                itemCount: 1 + (logs.isEmpty ? 1 : logs.length),
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return SessionDetailHeader(details: details);
                  }
                  if (logs.isEmpty) {
                    return MutedMessage(
                      t.logs.detailEmpty,
                      key: const ValueKey('session-detail-empty'),
                    );
                  }
                  final log = logs[index - 1];
                  return PieceLogDetailTile(
                    log: log,
                    onEditMood: () => PieceMoodForm.show(context, log),
                  );
                },
              );
          }
        },
      ),
    );
  }
}
