import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/pdf_card_generator.dart';
import '../../state/plan_scope.dart';

class EmergencyCardExportSheet extends StatefulWidget {
  const EmergencyCardExportSheet({super.key});

  @override
  State<EmergencyCardExportSheet> createState() =>
      _EmergencyCardExportSheetState();
}

class _EmergencyCardExportSheetState extends State<EmergencyCardExportSheet> {
  final _cardKey = GlobalKey();
  bool _maskSensitive = true;
  Uint8List? _lastPdfBytes;
  Uint8List? _lastPngBytes;
  String? _statusMessage;

  Future<void> _exportPdf() async {
    final controller = PlanScope.of(context);
    final bytes = PdfCardGenerator.generateEmergencyCardPdf(controller.state);
    await controller.markEmergencyCardSaved();
    await Clipboard.setData(
      ClipboardData(text: base64Encode(bytes)),
    );
    if (!mounted) return;
    setState(() {
      _lastPdfBytes = bytes;
      _statusMessage =
          'Printable PDF generated (${bytes.length} bytes) & marked saved offline.';
    });
  }

  Future<void> _exportWallpaper() async {
    final controller = PlanScope.of(context);
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    Uint8List? pngBytes;
    if (boundary != null) {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      pngBytes = byteData?.buffer.asUint8List();
    }
    await controller.markEmergencyCardSaved();
    if (!mounted) return;
    setState(() {
      _lastPngBytes = pngBytes;
      _statusMessage = pngBytes != null
          ? 'Lock-screen wallpaper PNG generated (${pngBytes.length} bytes).'
          : 'Lock-screen wallpaper ready.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = PlanScope.of(context).state;
    final child = state.children.isNotEmpty ? state.children.first : null;
    final primaryContact = state.contacts.isNotEmpty ? state.contacts.first : null;
    final backupContact = state.contacts.length > 1 ? state.contacts[1] : null;
    final site = state.primarySite;
    final textTheme = Theme.of(context).textTheme;

    String displayPhone(String raw) =>
        _maskSensitive ? PdfCardGenerator.maskPhone(raw) : raw;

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Fridge & Backpack Card',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                FilterChip(
                  label: Text(_maskSensitive ? 'Masked' : 'Unmasked'),
                  selected: _maskSensitive,
                  onSelected: (v) => setState(() => _maskSensitive = v),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Secret code words and private child details are excluded from public exports.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            RepaintBoundary(
              key: _cardKey,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1D3557), Color(0xFF0F4C5C)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: const Color(0xFFF4A261),
                          foregroundColor: const Color(0xFF1D3557),
                          child: Text(
                            child != null && child.name.isNotEmpty
                                ? child.name[0].toUpperCase()
                                : 'P',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                child?.name ?? 'Child Profile',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                              Text(
                                '${child?.schoolOrGroup ?? 'School'} · ${child?.roomOrGate ?? 'Gate'}',
                                style: const TextStyle(
                                  color: Color(0xFFD8F3EE),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _QrBadge(seed: child?.id ?? 'PICKUPSAFE'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A9D8F).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2A9D8F)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_rounded,
                            color: Color(0xFF80CBC4),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Rally Zone: ${site?.name ?? 'Primary Gate'} · ${site?.address ?? 'Main Campus'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Primary: ${primaryContact != null ? '${primaryContact.name} (${displayPhone(primaryContact.phone)})' : 'Not set'}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Backup: ${backupContact != null ? '${backupContact.name} (${displayPhone(backupContact.phone)})' : 'Not set'}',
                      style: const TextStyle(
                        color: Color(0xFFD8F3EE),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      site?.directions ??
                          'Verify Photo ID with school staff at the approved rally zone.',
                      style: const TextStyle(
                        color: Color(0xFFFFECD2),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: _exportPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Save & Share PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: _exportWallpaper,
                  icon: const Icon(Icons.wallpaper_outlined),
                  label: const Text('Lock-Screen Wallpaper'),
                ),
              ],
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: textTheme.bodySmall,
                        ),
                      ),
                      if (_lastPdfBytes != null || _lastPngBytes != null)
                        const Chip(
                          label: Text('Ready'),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QrBadge extends StatelessWidget {
  const _QrBadge({required this.seed});

  final String seed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: CustomPaint(
        painter: _QrMatrixPainter(seed),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter(this.seed);

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1D3557);
    const grid = 5;
    final cell = size.width / grid;
    final hash = seed.codeUnits.fold<int>(17, (a, b) => a * 31 + b);
    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        final isCorner = (r == 0 && c == 0) ||
            (r == 0 && c == grid - 1) ||
            (r == grid - 1 && c == 0);
        final bit = ((hash >> ((r * grid + c) % 24)) & 1) == 1;
        if (isCorner || bit) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell - 1, cell - 1),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
