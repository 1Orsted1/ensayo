import 'package:ensayo/domain/progress/focus_area.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/widgets/muted_message.dart';
import 'package:ensayo/presentation/plan/widgets/section_label.dart';
import 'package:ensayo/presentation/progress/widgets/focus_area_row.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// The pieces of the latest session, or a calm line for free practice.
class FocusAreasSection extends StatelessWidget {
  const FocusAreasSection({required this.areas, super.key});

  final List<FocusArea> areas;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(t.progress.recap.focusAreas),
        if (areas.isEmpty)
          MutedMessage(t.logs.detailEmpty)
        else
          for (var i = 0; i < areas.length; i++) ...[
            if (i > 0) const Gap(EnsayoSpacing.sm),
            FocusAreaRow(
              key: ValueKey('progress-focus-area-$i'),
              area: areas[i],
            ),
          ],
      ],
    );
  }
}
