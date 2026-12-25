import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Screen-reader and voice-read guidance helper.
abstract final class VoiceReader {
  static Future<void> speak(BuildContext context, String text) async {
    final view = View.of(context);
    await SemanticsService.sendAnnouncement(
      view,
      text,
      Directionality.of(context),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.volume_up_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text('Voice Guide: $text')),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
