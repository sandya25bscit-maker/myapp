import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/safety_illustrations.dart';
import '../../models/pickup_plan_state.dart';
import '../../state/plan_scope.dart';

class ThemeSelectionScreen extends StatefulWidget {
  const ThemeSelectionScreen({super.key});

  @override
  State<ThemeSelectionScreen> createState() => _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends State<ThemeSelectionScreen> {
  CalmingTheme? _previewTheme;

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final activeTheme = _previewTheme ?? controller.calmingTheme;
    final brightness = Theme.of(context).brightness;
    final previewSpec = ThemePaletteSpec.resolve(
      calmingTheme: activeTheme,
      safetyMode: controller.safetyMode,
      brightness: brightness,
    );
    final textTheme = Theme.of(context).textTheme;

    return WarmHorizonSurface(
      overrideTheme: activeTheme,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Calming Themes',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Live Preview',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const SafetyLanternBadge(size: 46),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      activeTheme.label,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      activeTheme.description,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                label: const Text('WCAG AA'),
                                backgroundColor: previewSpec.confirmColor
                                    .withValues(alpha: 0.18),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const NeighborhoodMapIllustration(height: 84),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Choose Your Calming Palette',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...CalmingTheme.values.map((theme) {
                    final spec = ThemePaletteSpec.resolve(
                      calmingTheme: theme,
                      safetyMode: SafetyMode.prepare,
                      brightness: Brightness.light,
                    );
                    final isSelected = theme == controller.calmingTheme;
                    final isPreviewing = theme == activeTheme;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  spec.gradientStart,
                                  spec.gradientEnd,
                                ],
                              ),
                              border: Border.all(
                                color: spec.accent,
                                width: isPreviewing ? 2.2 : 1,
                              ),
                            ),
                          ),
                          title: Text(
                            theme.label,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(theme.description),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: spec.confirmColor,
                                )
                              : OutlinedButton(
                                  onPressed: () {
                                    setState(() => _previewTheme = theme);
                                    controller.setCalmingTheme(theme);
                                  },
                                  child: const Text('Apply'),
                                ),
                          onTap: () {
                            setState(() => _previewTheme = theme);
                            controller.setCalmingTheme(theme);
                          },
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
