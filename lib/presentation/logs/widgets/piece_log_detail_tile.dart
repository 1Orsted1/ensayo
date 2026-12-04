import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/session/session_labels.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class PieceLogDetailTile extends StatelessWidget {
  const PieceLogDetailTile({
    required this.log,
    required this.onEditMood,
    super.key,
  });

  final PieceLog log;
  final VoidCallback onEditMood;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final color = context.colorScheme;
    final mood = log.mood;
    final tempo = log.tempoBpm;
    final note = log.note;
    final id = log.id;

    return Card(
      key: ValueKey('piece-log-$id'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(log.pieceTitle, style: text.titleMedium)),
                const Gap(12),
                Text('${log.minutes}', style: text.headlineSmall),
                const Gap(4),
                Text(t.logs.minutes, style: text.labelSmall),
              ],
            ),
            if (tempo != null)
              Text(
                '$tempo ${t.plan.bpmUnit}',
                style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
              ),
            if (note != null && note.isNotEmpty) ...[
              const Gap(8),
              Text(note, style: text.bodyMedium),
            ],
            const Gap(12),
            // Wraps so long translations push the button to its own line.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  key: ValueKey('piece-log-$id-mood'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      mood == null
                          ? Icons.radio_button_unchecked
                          : sessionMoodIcon(mood),
                      size: 20,
                      color: mood == null
                          ? color.onSurfaceVariant
                          : color.primary,
                    ),
                    const Gap(8),
                    Flexible(
                      child: Text(
                        mood == null
                            ? t.logs.noMood
                            : sessionMoodLabel(t, mood),
                        style: text.bodyMedium?.copyWith(
                          color: mood == null ? color.onSurfaceVariant : null,
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  key: ValueKey('piece-log-$id-edit'),
                  onPressed: onEditMood,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(t.logs.editMood),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
