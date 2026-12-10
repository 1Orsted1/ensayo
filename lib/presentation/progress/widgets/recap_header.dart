import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// "LAST SESSION · {date}" over a soft "Well done!".
class RecapHeader extends StatelessWidget {
  const RecapHeader({required this.startedAt, super.key});

  final DateTime startedAt;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;
    final colors = context.colorScheme;
    final date = MaterialLocalizations.of(context).formatMediumDate(startedAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.progress.recap.lastSession(date: date),
          style: text.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            letterSpacing: 1.2,
          ),
        ),
        const Gap(4),
        Text(
          t.progress.recap.wellDone,
          style: text.headlineLarge?.copyWith(color: colors.primary),
        ),
      ],
    );
  }
}
