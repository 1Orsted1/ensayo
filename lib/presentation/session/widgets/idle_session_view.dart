import 'package:ensayo/application/session/session_bloc.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/widgets/brand_title.dart';
import 'package:ensayo/presentation/dashboard/widgets/quick_start_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Session tab with nothing running: the same start entry as Home.
/// Opening the tab never starts a session; only the button does.
class IdleSessionView extends StatelessWidget {
  const IdleSessionView({required this.starting, super.key});

  /// Restoring or starting: the button ignores taps so a double tap can't
  /// start twice.
  final bool starting;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: const BrandTitle()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          QuickStartCard(
            eyebrow: t.home.quickStart.eyebrow,
            title: t.home.quickStart.title,
            subtitle: t.home.quickStart.subtitle,
            buttonLabel: t.quickStartCard.startSession,
            onStart: () {
              if (starting) return;
              context.read<SessionBloc>().add(
                const SessionEvent.startRequested(),
              );
            },
          ),
        ],
      ),
    );
  }
}
