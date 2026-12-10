import 'package:ensayo/application/progress/progress_bloc.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/widgets/brand_title.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/progress/widgets/progress_recap_section.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Progress is one scrolling page: the title, the recap of the latest
/// session, then the finished-session Logs.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;

    return Scaffold(
      appBar: AppBar(title: const BrandTitle()),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Text(t.progress.title, style: text.headlineMedium),
            ),
          ),
          const ProgressRecapSection(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Text(t.logs.title, style: text.titleLarge),
            ),
          ),
          // A mood edited in a log's details can change the recap's flow.
          LogsScreen(
            onDetailClosed: () =>
                context.read<ProgressBloc>().add(const ProgressEvent.started()),
          ),
        ],
      ),
    );
  }
}
