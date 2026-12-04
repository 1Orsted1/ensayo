import 'package:ensayo/domain/session/session_details.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';

class SessionDetailHeader extends StatelessWidget {
  const SessionDetailHeader({required this.details, super.key});

  final SessionDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final localizations = MaterialLocalizations.of(context);
    final session = details.session;
    final startedAt = session.startedAt.toLocal();
    final endedAt = session.endedAt ?? session.startedAt;
    final minutes = endedAt.difference(session.startedAt).inMinutes;
    final pieceCount = details.logs.length;

    return Padding(
      key: const ValueKey('session-detail-header'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.formatMediumDate(startedAt),
                  style: context.textStyle.titleLarge,
                ),
                Text(
                  localizations.formatTimeOfDay(
                    TimeOfDay.fromDateTime(startedAt),
                  ),
                  style: context.textStyle.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  t.logs.pieceCount(n: pieceCount, count: pieceCount),
                  style: context.textStyle.bodyMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$minutes', style: context.textStyle.headlineMedium),
              Text(t.logs.minutes, style: context.textStyle.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
