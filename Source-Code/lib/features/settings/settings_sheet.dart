import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/plan_exporter.dart';
import '../../core/widgets/offline_status_badge.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';
import 'theme_selection_screen.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  Future<void> _copyExport(BuildContext context) async {
    final controller = PlanScope.of(context);
    final summary = PlanExporter.toPlainText(controller.state);
    await Clipboard.setData(ClipboardData(text: summary));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency plan summary copied to clipboard'),
      ),
    );
  }

  Future<void> _previewExport(BuildContext context) async {
    final controller = PlanScope.of(context);
    final summary = PlanExporter.toPlainText(controller.state);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Emergency Plan Summary'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: SelectableText(
              summary,
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: summary));
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Summary copied to clipboard')),
              );
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy All'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final controller = PlanScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset to sample data?'),
        content: const Text(
          'This replaces all saved children, contacts, checklists, sites, and logs on this device with the starter sample plan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetToSampleData();
      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restored starter sample plan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.pickupColors;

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
              'Settings & Export',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'PickupSafe v1.0.0 · Offline-first local storage',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Appearance',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
              ],
              selected: {controller.themeMode},
              onSelectionChanged: (values) =>
                  controller.setThemeMode(values.first),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ThemeSelectionScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.palette_outlined),
              label: Text(
                'Calming Themes (${controller.calmingTheme.label})',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Language & Plain Language',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<AppLanguage>(
              initialValue: controller.state.appLanguage,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.translate_rounded),
                labelText: 'App Language',
              ),
              items: AppLanguage.values
                  .map(
                    (lang) => DropdownMenuItem(
                      value: lang,
                      child: Text(lang.label),
                    ),
                  )
                  .toList(),
              onChanged: (lang) {
                if (lang != null) controller.setAppLanguage(lang);
              },
            ),
            SwitchListTile(
              value: controller.state.plainLanguageMode,
              contentPadding: EdgeInsets.zero,
              title: const Text('Plain Language Mode'),
              subtitle: const Text('Use short, easy-to-read instructions'),
              onChanged: controller.setPlainLanguageMode,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Accessibility & Sensory',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            Row(
              children: [
                const Text('Font Size'),
                Expanded(
                  child: Slider(
                    value: controller.state.fontScale,
                    min: 0.9,
                    max: 1.35,
                    divisions: 9,
                    label: '${(controller.state.fontScale * 100).round()}%',
                    onChanged: controller.setFontScale,
                  ),
                ),
              ],
            ),
            SwitchListTile(
              value: controller.state.reducedMotion,
              contentPadding: EdgeInsets.zero,
              title: const Text('Reduced Motion'),
              subtitle: const Text('Minimize animated transitions'),
              onChanged: controller.setReducedMotion,
            ),
            SwitchListTile(
              value: controller.state.lowStimulusMode,
              contentPadding: EdgeInsets.zero,
              title: const Text('Low-Stimulus Theme'),
              subtitle: const Text('Soften colors for sensory comfort'),
              onChanged: controller.setLowStimulusMode,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Privacy & Offline Storage',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            const OfflineStatusBadge(),
            const SizedBox(height: AppSpacing.xs),
            SwitchListTile(
              value: controller.state.biometricLockEnabled,
              contentPadding: EdgeInsets.zero,
              title: const Text('Biometric Quick Lock'),
              subtitle: const Text('Require device unlock when supported'),
              onChanged: controller.setBiometricLockEnabled,
            ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final pinCtrl = TextEditingController();
                    final saved = await showDialog<String>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(
                          controller.state.hasChildEditPin
                              ? 'Update Child Edit PIN'
                              : 'Set Child Edit PIN',
                        ),
                        content: TextField(
                          controller: pinCtrl,
                          obscureText: true,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: '4+ digit PIN (blank to clear)',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.of(ctx).pop(pinCtrl.text),
                            child: const Text('Save PIN'),
                          ),
                        ],
                      ),
                    );
                    pinCtrl.dispose();
                    if (saved != null) {
                      await controller.setChildEditPin(saved);
                    }
                  },
                  icon: const Icon(Icons.pin_outlined),
                  label: Text(
                    controller.state.hasChildEditPin
                        ? 'Update Child PIN'
                        : 'Set Child Edit PIN',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: controller.markSyncedNow,
                  icon: const Icon(Icons.sync_rounded),
                  label: const Text('Mark Synced'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Share or Print Plan',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: () => _copyExport(context),
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Copy Plan Summary'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _previewExport(context),
                  icon: const Icon(Icons.preview_outlined),
                  label: const Text('Preview Text'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              color: colors.warningContainer.withValues(alpha: 0.4),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm + 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: colors.onWarningContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Data stays on this device only (unencrypted local JSON). Use fictional details for demos and keep a printed backup copy.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onWarningContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(color: colorScheme.error.withValues(alpha: 0.6)),
              ),
              onPressed: () => _confirmReset(context),
              icon: const Icon(Icons.restore_outlined),
              label: const Text('Reset to Sample Data'),
            ),
            if (AuthScope.maybeOf(context) != null) ...[
              const SizedBox(height: AppSpacing.lg),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              _AccountSessionSection(
                onCloseSheet: () => Navigator.of(context).pop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountSessionSection extends StatelessWidget {
  const _AccountSessionSection({required this.onCloseSheet});

  final VoidCallback onCloseSheet;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (user != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Account & Session',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${user.fullName} · ${user.role.label}',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () async {
              onCloseSheet();
              await auth.logout();
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Offline Emergency Access',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Viewing local emergency plan without an active sign-in session.',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          onPressed: () {
            onCloseSheet();
            auth.exitOfflineEmergencyView();
          },
          icon: const Icon(Icons.login_rounded),
          label: const Text('Go to Sign In'),
        ),
      ],
    );
  }
}
