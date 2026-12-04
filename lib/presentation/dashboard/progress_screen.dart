import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/core/widgets/brand_title.dart';
import 'package:ensayo/presentation/logs/logs_screen.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Progress hosts the finished-session Logs until it has charts of its own.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = context.textStyle;

    return Scaffold(
      appBar: AppBar(title: const BrandTitle()),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.progress.title, style: text.headlineMedium),
                const Gap(16),
                Text(t.logs.title, style: text.titleLarge),
              ],
            ),
          ),
          const Expanded(child: LogsScreen()),
        ],
      ),
    );
  }
}
