import 'package:ensayo/domain/plan/piece.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/plan_labels.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ArchivedPieceRow extends StatelessWidget {
  const ArchivedPieceRow({required this.piece, super.key});
  final Piece piece;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final composer = piece.composer;
    return Row(
      children: [
        Icon(Icons.inventory_2_outlined, color: colors.onSurfaceVariant),
        const Gap(16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(piece.title, style: text.titleMedium),
              Text(
                [statusLabel(t, piece.status), ?composer].join(' · '),
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
