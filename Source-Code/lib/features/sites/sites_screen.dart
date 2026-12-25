import 'package:material_ui/material_ui.dart';

import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/section_header.dart';
import '../../models/auth_user.dart';
import '../../models/pickup_site.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';
import 'rally_zone_board_screen.dart';
import 'site_form_screen.dart';
import 'widgets/site_card.dart';

class SitesScreen extends StatelessWidget {
  const SitesScreen({super.key});

  Future<void> _openForm(BuildContext context, {PickupSite? existing}) async {
    final controller = PlanScope.of(context);
    final result = await Navigator.of(context).push<PickupSite>(
      MaterialPageRoute(
        builder: (_) => SiteFormScreen(existing: existing),
      ),
    );
    if (result != null) {
      await controller.upsertSite(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, PickupSite site) async {
    final controller = PlanScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${site.name}?'),
        content: const Text(
          'If this was the primary site, the next remaining site will be promoted automatically.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteSite(site.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);
    final sites = [...controller.state.sites]
      ..sort((a, b) => (b.isPrimary ? 1 : 0).compareTo(a.isPrimary ? 1 : 0));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: 'Reunification & Safe Sites (${sites.length})',
                subtitle:
                    'Save at least one primary gate and one backup location off campus.',
                trailing: Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RallyZoneBoardScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: const Text('Rally Zones'),
                    ),
                    if (perms.canManageSites)
                      FilledButton.icon(
                        onPressed: () => _openForm(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Site'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: sites.isEmpty
                    ? EmptyStateView(
                        icon: Icons.location_on_outlined,
                        title: 'No pickup sites saved',
                        message:
                            'Add your primary school gate and a backup reunification hall.',
                        actionLabel:
                            perms.canManageSites ? 'Add Site' : null,
                        onAction: perms.canManageSites
                            ? () => _openForm(context)
                            : null,
                      )
                    : ListView.separated(
                        itemCount: sites.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 2),
                        itemBuilder: (context, index) {
                          final site = sites[index];
                          return SiteCard(
                            site: site,
                            onSetPrimary: perms.canManageSites
                                ? () => controller.setPrimarySite(site.id)
                                : () {},
                            onEdit: perms.canManageSites
                                ? () => _openForm(context, existing: site)
                                : () {},
                            onDelete: perms.canManageSites
                                ? () => _confirmDelete(context, site)
                                : () {},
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
