import 'package:material_ui/material_ui.dart';

import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/auth_user.dart';
import '../../models/community_resource.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';

class CommunityGuidanceScreen extends StatelessWidget {
  const CommunityGuidanceScreen({super.key});

  IconData _iconFor(ResourceCategory category) => switch (category) {
        ResourceCategory.assemblyPoint => Icons.groups_outlined,
        ResourceCategory.meetingLocation => Icons.place_outlined,
        ResourceCategory.verifiedShelter => Icons.home_work_outlined,
        ResourceCategory.helpline => Icons.support_agent_outlined,
        ResourceCategory.pickupRules => Icons.rule_outlined,
        ResourceCategory.announcement => Icons.campaign_outlined,
      };

  Future<void> _openEditor(
    BuildContext context, {
    CommunityResource? existing,
  }) async {
    final controller = PlanScope.of(context);
    final result = await showModalBottomSheet<CommunityResource>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ResourceEditorSheet(existing: existing),
    );
    if (result != null) {
      await controller.upsertCommunityResource(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final resources = controller.state.effectiveCommunityResources;
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Community Resource Directory',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            if (perms.canManageSites)
              IconButton(
                tooltip: 'Add community resource',
                onPressed: () => _openEditor(context),
                icon: const Icon(Icons.add_circle_outline),
              ),
          ],
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: resources.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
          itemBuilder: (context, index) {
            final res = resources[index];
            return Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorScheme.primaryContainer,
                              foregroundColor: colorScheme.onPrimaryContainer,
                              child: Icon(_iconFor(res.category)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    res.category.label,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    res.title,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (perms.canManageSites)
                              IconButton(
                                tooltip: 'Update resource',
                                onPressed: () =>
                                    _openEditor(context, existing: res),
                                icon: const Icon(Icons.edit_outlined, size: 20),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(res.details, style: textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        Text(
                          'Contact / Location: ${res.contactInfo}',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Last verified: ${DateFormatters.dateTime(res.lastVerifiedAt)} by ${res.verifiedBy}',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ResourceEditorSheet extends StatefulWidget {
  const _ResourceEditorSheet({this.existing});

  final CommunityResource? existing;

  @override
  State<_ResourceEditorSheet> createState() => _ResourceEditorSheetState();
}

class _ResourceEditorSheetState extends State<_ResourceEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late ResourceCategory _category;
  late final TextEditingController _titleController;
  late final TextEditingController _detailsController;
  late final TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _category = e?.category ?? ResourceCategory.announcement;
    _titleController = TextEditingController(text: e?.title ?? '');
    _detailsController = TextEditingController(text: e?.details ?? '');
    _contactController = TextEditingController(text: e?.contactInfo ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      CommunityResource(
        id: widget.existing?.id ??
            'res_${DateTime.now().microsecondsSinceEpoch}',
        category: _category,
        title: _titleController.text.trim(),
        details: _detailsController.text.trim(),
        contactInfo: _contactController.text.trim(),
        lastVerifiedAt: DateTime.now(),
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
                widget.existing == null
                    ? 'Add Community Resource'
                    : 'Update Community Resource',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ResourceCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ResourceCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _detailsController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Details'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _contactController,
                decoration:
                    const InputDecoration(labelText: 'Contact / Location'),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Save & Mark Verified'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
