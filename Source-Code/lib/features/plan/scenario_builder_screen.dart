import 'package:material_ui/material_ui.dart';

import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_header.dart';
import '../../models/auth_user.dart';
import '../../models/scenario_plan.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';

class ScenarioBuilderScreen extends StatelessWidget {
  const ScenarioBuilderScreen({super.key});

  IconData _iconFor(ScenarioType type) => switch (type) {
        ScenarioType.weatherClosure => Icons.thunderstorm_outlined,
        ScenarioType.powerOutage => Icons.power_off_outlined,
        ScenarioType.lockdownShelter => Icons.lock_outline_rounded,
        ScenarioType.medicalDelay => Icons.medical_services_outlined,
        ScenarioType.earlyDismissal => Icons.schedule_send_outlined,
      };

  Future<void> _openEditor(BuildContext context, ScenarioPlan plan) async {
    final controller = PlanScope.of(context);
    final updated = await showModalBottomSheet<ScenarioPlan>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ScenarioEditorSheet(plan: plan),
    );
    if (updated != null) {
      await controller.upsertScenario(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final scenarios = controller.state.effectiveScenarios;
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                title: 'Smart Scenario Plan Builder',
                subtitle:
                    'Verified school procedures saved offline for 5 common emergencies.',
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: ListView.separated(
                  itemCount: scenarios.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm + 2),
                  itemBuilder: (context, index) {
                    final plan = scenarios[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: plan.isCustomized
                                      ? colors.readyContainer
                                      : colorScheme.primaryContainer,
                                  foregroundColor: plan.isCustomized
                                      ? colors.onReadyContainer
                                      : colorScheme.onPrimaryContainer,
                                  child: Icon(_iconFor(plan.type)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plan.type.label,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        plan.type.subtitle,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    plan.isCustomized
                                        ? 'Customized'
                                        : 'School Guide',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _ScenarioLine(
                              label: 'Responsible',
                              value: plan.responsibleAdult,
                            ),
                            _ScenarioLine(
                              label: 'Meeting spot',
                              value: plan.meetingLocation,
                            ),
                            _ScenarioLine(
                              label: 'Items',
                              value: plan.itemsToBring,
                            ),
                            _ScenarioLine(
                              label: 'Confirmation',
                              value: plan.arrivalConfirmation,
                            ),
                            _ScenarioLine(
                              label: 'Backup adult',
                              value: plan.backupAdult,
                            ),
                            if (plan.additionalInstructions.isNotEmpty)
                              _ScenarioLine(
                                label: 'Guidance',
                                value: plan.additionalInstructions,
                              ),
                            if (perms.canManageChecklists) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Align(
                                alignment: Alignment.centerRight,
                                child: OutlinedButton.icon(
                                  onPressed: () => _openEditor(context, plan),
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  label: const Text('Configure Plan'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScenarioLine extends StatelessWidget {
  const _ScenarioLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              '$label:',
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenarioEditorSheet extends StatefulWidget {
  const _ScenarioEditorSheet({required this.plan});

  final ScenarioPlan plan;

  @override
  State<_ScenarioEditorSheet> createState() => _ScenarioEditorSheetState();
}

class _ScenarioEditorSheetState extends State<_ScenarioEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _responsibleController;
  late final TextEditingController _locationController;
  late final TextEditingController _itemsController;
  late final TextEditingController _confirmationController;
  late final TextEditingController _backupController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    _responsibleController = TextEditingController(text: p.responsibleAdult);
    _locationController = TextEditingController(text: p.meetingLocation);
    _itemsController = TextEditingController(text: p.itemsToBring);
    _confirmationController =
        TextEditingController(text: p.arrivalConfirmation);
    _backupController = TextEditingController(text: p.backupAdult);
    _notesController = TextEditingController(text: p.additionalInstructions);
  }

  @override
  void dispose() {
    _responsibleController.dispose();
    _locationController.dispose();
    _itemsController.dispose();
    _confirmationController.dispose();
    _backupController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      widget.plan.copyWith(
        responsibleAdult: _responsibleController.text.trim(),
        meetingLocation: _locationController.text.trim(),
        itemsToBring: _itemsController.text.trim(),
        arrivalConfirmation: _confirmationController.text.trim(),
        backupAdult: _backupController.text.trim(),
        additionalInstructions: _notesController.text.trim(),
        isCustomized: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.lg + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Configure ${widget.plan.type.label}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _responsibleController,
                decoration:
                    const InputDecoration(labelText: 'Responsible pickup adult'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _locationController,
                decoration:
                    const InputDecoration(labelText: 'Approved meeting location'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _itemsController,
                decoration: const InputDecoration(labelText: 'Items to bring'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _confirmationController,
                decoration: const InputDecoration(
                  labelText: 'Arrival confirmation method',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _backupController,
                decoration:
                    const InputDecoration(labelText: 'Backup pickup adult'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Additional school instructions',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Scenario Plan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
