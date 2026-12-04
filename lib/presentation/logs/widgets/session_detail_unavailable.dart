import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/widgets/muted_message.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shown for a missing, discarded or in-progress session: no editor, just a
/// way back.
class SessionDetailUnavailable extends StatelessWidget {
  const SessionDetailUnavailable({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Center(
      key: const ValueKey('session-detail-unavailable'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MutedMessage(t.logs.detailUnavailable),
            FilledButton(
              key: const ValueKey('session-detail-back'),
              // `go`, not `pop`: a deep link may have no Logs page below.
              onPressed: () => context.go('/logs'),
              child: Text(t.logs.backToLogs),
            ),
          ],
        ),
      ),
    );
  }
}
