import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/code_word_vault.dart';
import '../../../state/plan_scope.dart';

class CodeWordVaultCard extends StatefulWidget {
  const CodeWordVaultCard({
    super.key,
    required this.canEdit,
  });

  final bool canEdit;

  @override
  State<CodeWordVaultCard> createState() => _CodeWordVaultCardState();
}

class _CodeWordVaultCardState extends State<CodeWordVaultCard> {
  bool _revealed = false;

  Future<void> _copy(BuildContext context, String word) async {
    await Clipboard.setData(ClipboardData(text: word));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Code word copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final vault = controller.state.effectiveVault;
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.vpn_key_outlined, color: colors.ready),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Secret Phonetic Code Word Vault',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _revealed ? 'Hide code word' : 'Reveal code word',
                  onPressed: () => setState(() => _revealed = !_revealed),
                  icon: Icon(
                    _revealed
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.readyContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _revealed ? vault.codeWord : '•••••• ••••••',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy code word',
                        onPressed: () => _copy(context, vault.codeWord),
                        icon: const Icon(Icons.copy_rounded, size: 20),
                      ),
                    ],
                  ),
                  if (_revealed) ...[
                    const SizedBox(height: 4),
                    Text(
                      vault.phoneticHint,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.canEdit) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      final nextWord = CodeWordVault.generateRandom();
                      controller.updateCodeWordVault(
                        vault.copyWith(
                          codeWord: nextWord,
                          lastRotatedAt: DateTime.now(),
                        ),
                      );
                      setState(() => _revealed = true);
                    },
                    icon: const Icon(Icons.casino_outlined, size: 18),
                    label: const Text('Generate New'),
                  ),
                  ChoiceChip(
                    label: Text(
                      vault.rotationReminderDays > 0
                          ? 'Rotate every ${vault.rotationReminderDays}d'
                          : 'Rotation reminder: Off',
                    ),
                    selected: vault.rotationReminderDays > 0,
                    onSelected: (_) {
                      final nextDays = switch (vault.rotationReminderDays) {
                        0 => 14,
                        14 => 30,
                        30 => 60,
                        _ => 0,
                      };
                      controller.updateCodeWordVault(
                        vault.copyWith(rotationReminderDays: nextDays),
                      );
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Practice Saying It With Your Child (${vault.practiceCount}x): Say "${_revealed ? vault.codeWord : '••••••'}" together.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.updateCodeWordVault(
                        vault.copyWith(practiceCount: vault.practiceCount + 1),
                      );
                    },
                    child: const Text('Practiced'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Additional verification only — always pair with photo ID and authorized adult list.',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
