import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

class StatusBroadcastSheet extends StatelessWidget {
  const StatusBroadcastSheet({super.key});

  static const List<String> templates = [
    'On my way.',
    'Estimated arrival in 12 minutes.',
    'Backup adult assigned.',
    'Running late.',
    'Please hold the child safely.',
    'Pickup authorization updated.',
    'Child picked up safely.',
    'All clear.',
  ];

  Future<void> _copy(BuildContext context, String message) async {
    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied: "$message"')),
    );
  }

  Future<void> _share(BuildContext context, String message) async {
    await Clipboard.setData(ClipboardData(text: message));
    try {
      await SystemChannels.platform.invokeMethod<void>(
        'Share.share',
        <String, dynamic>{'text': message},
      );
    } catch (_) {
      // Fallback when platform share sheet is unavailable (e.g. desktop/tests).
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ready to share: "$message"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'One-Tap Status Broadcast',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Copy or share a calm, pre-written update with your trusted circle.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            ...templates.map(
              (msg) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  child: ListTile(
                    title: Text(
                      msg,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Copy status',
                          onPressed: () => _copy(context, msg),
                          icon: const Icon(Icons.copy_outlined, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Share status',
                          onPressed: () => _share(context, msg),
                          icon: const Icon(Icons.share_outlined, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
