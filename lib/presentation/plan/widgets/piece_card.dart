import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/domain/plan/piece_status.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/plan_labels.dart';
import 'package:ensayo/presentation/plan/widgets/archived_piece_row.dart';
import 'package:ensayo/presentation/plan/widgets/status_pill.dart';
import 'package:ensayo/presentation/plan/widgets/tag_label.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// V2 piece card: tonal and roomy while active, mint once performance-ready,
/// and a compact outlined row once archived.
class PieceCard extends StatelessWidget {
  const PieceCard({super.key, required this.piece, required this.onTap});
  final Piece piece;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final composer = piece.composer;
    final bpm = piece.targetBpm;
    final archived = piece.status == PieceStatus.archived;
    final ready = piece.status == PieceStatus.performanceReady;
    final ink = ready ? colors.onPrimaryContainer : colors.onSurface;
    final muted = ready ? colors.onPrimaryContainer : colors.onSurfaceVariant;

    const round = Radius.circular(EnsayoRadius.extraLargeIncreased);
    const tight = Radius.circular(EnsayoRadius.medium);
    final shape = archived
        ? RoundedRectangleBorder(
            side: BorderSide(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(EnsayoRadius.largeIncreased),
          )
        : RoundedRectangleBorder(
            // One tight corner per card, as in the V2 frames.
            borderRadius: BorderRadius.only(
              topLeft: round,
              topRight: ready ? tight : round,
              bottomLeft: round,
              bottomRight: ready ? round : tight,
            ),
          );

    return Card(
      color: archived
          ? colors.surface
          : ready
          ? colors.primaryContainer
          : colors.surfaceContainer,
      shape: shape,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(archived ? EnsayoSpacing.md : 24),
          child: archived
              ? ArchivedPieceRow(piece: piece)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(label: statusLabel(t, piece.status), color: ink),
                    const Gap(16),
                    Text(
                      piece.title,
                      style: text.headlineSmall?.copyWith(color: ink),
                    ),
                    if (composer != null) ...[
                      const Gap(2),
                      Text(
                        composer,
                        style: text.bodyMedium?.copyWith(color: muted),
                      ),
                    ],
                    if (bpm != null) ...[
                      const Gap(16),
                      Text(
                        t.plan.form.tempoLabel,
                        style: text.labelSmall?.copyWith(color: muted),
                      ),
                      const Gap(2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$bpm',
                            style: text.titleLarge?.copyWith(
                              fontFamily: EnsayoFonts.ui,
                              color: ink,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            t.plan.bpmUnit,
                            style: text.titleMedium?.copyWith(color: ink),
                          ),
                        ],
                      ),
                    ],
                    if (piece.tags.isNotEmpty) ...[
                      const Gap(16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final tag in piece.tags)
                            TagLabel(focusTagLabel(t, tag), color: muted),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
