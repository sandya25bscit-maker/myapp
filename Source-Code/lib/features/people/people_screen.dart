import 'package:material_ui/material_ui.dart';

import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/auth_user.dart';
import '../../models/authorized_contact.dart';
import '../../models/child_profile.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';
import '../incident/widgets/status_broadcast_sheet.dart';
import 'child_form_screen.dart';
import 'contact_form_screen.dart';
import 'one_time_pass_screen.dart';
import 'widgets/child_card.dart';
import 'widgets/code_word_vault_card.dart';
import 'widgets/contact_card.dart';

enum _PeopleTab { children, contacts }

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  _PeopleTab _tab = _PeopleTab.children;
  ContactCategory? _selectedCategory;
  String _query = '';

  Future<void> _openChildForm(
    BuildContext context, {
    ChildProfile? existing,
  }) async {
    final controller = PlanScope.of(context);
    if (controller.state.hasChildEditPin) {
      final verified = await showDialog<bool>(
        context: context,
        builder: (ctx) => _PinUnlockDialog(
          onVerify: controller.verifyChildEditPin,
        ),
      );
      if (verified != true || !context.mounted) return;
    }

    final result = await Navigator.of(context).push<ChildProfile>(
      MaterialPageRoute(
        builder: (_) => ChildFormScreen(
          existing: existing,
          contacts: controller.state.contacts,
        ),
      ),
    );
    if (result != null) {
      await controller.upsertChild(result);
    }
  }

  Future<void> _openContactForm(
    BuildContext context, {
    AuthorizedContact? existing,
  }) async {
    final controller = PlanScope.of(context);
    final result = await Navigator.of(context).push<AuthorizedContact>(
      MaterialPageRoute(
        builder: (_) => ContactFormScreen(existing: existing),
      ),
    );
    if (result != null) {
      await controller.upsertContact(result);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context, {
    required String title,
    required String message,
    required Future<void> Function() onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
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
      await onConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);
    final state = controller.state;
    final q = _query.trim().toLowerCase();

    final filteredChildren = state.children.where((c) {
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.schoolOrGroup.toLowerCase().contains(q) ||
          c.roomOrGate.toLowerCase().contains(q) ||
          c.ageOrGrade.toLowerCase().contains(q);
    }).toList();

    final filteredContacts = state.contacts.where((c) {
      if (_selectedCategory != null && c.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.relationship.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final switcher = SegmentedButton<_PeopleTab>(
                    segments: [
                      ButtonSegment(
                        value: _PeopleTab.children,
                        icon: const Icon(Icons.child_care_outlined),
                        label: Text('Children (${state.children.length})'),
                      ),
                      ButtonSegment(
                        value: _PeopleTab.contacts,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: Text('Authorized (${state.contacts.length})'),
                      ),
                    ],
                    selected: {_tab},
                    onSelectionChanged: (values) =>
                        setState(() => _tab = values.first),
                  );

                  final canAdd = _tab == _PeopleTab.children
                      ? perms.canManageChildren
                      : perms.canManageContacts;

                  final addButton = canAdd
                      ? FilledButton.icon(
                          onPressed: () {
                            if (_tab == _PeopleTab.children) {
                              _openChildForm(context);
                            } else {
                              _openContactForm(context);
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: Text(
                            _tab == _PeopleTab.children
                                ? 'Add Child'
                                : 'Add Contact',
                          ),
                        )
                      : null;

                  if (constraints.maxWidth >= 560) {
                    return Row(
                      children: [
                        Expanded(child: switcher),
                        if (addButton != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          addButton,
                        ],
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      switcher,
                      if (addButton != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        addButton,
                      ],
                    ],
                  );
                },
              ),
              if (!perms.canManageChildren) ...[
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            perms.isRestrictedNeighbor
                                ? '${role.label}: Private child details and family codewords are protected.'
                                : '${role.label}: Read-only view of authorized pickup details.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm + 4),
              TextField(
                decoration: InputDecoration(
                  hintText: _tab == _PeopleTab.children
                      ? 'Search children, school, or gate...'
                      : 'Search contacts, relationship, or phone...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () => setState(() => _query = ''),
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: _tab == _PeopleTab.children
                    ? _buildChildrenList(context, filteredChildren, perms)
                    : _buildContactsList(context, filteredContacts, perms),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChildrenList(
    BuildContext context,
    List<ChildProfile> children,
    RolePermissions perms,
  ) {
    final controller = PlanScope.of(context);
    if (children.isEmpty) {
      return EmptyStateView(
        icon: Icons.child_care_outlined,
        title: _query.isEmpty ? 'No children added yet' : 'No matching children',
        message: _query.isEmpty
            ? 'Add each child’s classroom, dismissal gate, and medical notes.'
            : 'Try clearing your search filter.',
        actionLabel: _query.isEmpty && perms.canManageChildren
            ? 'Add Child'
            : null,
        onAction: _query.isEmpty && perms.canManageChildren
            ? () => _openChildForm(context)
            : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Swipe cards (${children.length})',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.85),
            padEnds: false,
            itemCount: children.length,
            itemBuilder: (context, index) {
              final rawChild = children[index];
              final child = perms.canViewPrivateChildInfo
                  ? rawChild
                  : rawChild.copyWith(
                      roomOrGate: perms.isRestrictedNeighbor
                          ? 'Shared at rally zone'
                          : rawChild.roomOrGate,
                      medicalNotes:
                          'Protected — visible to Parent/Guardian & Backup Adult only',
                    );
              final linked = controller.state.contacts
                  .where((cnt) => child.authorizedContactIds.contains(cnt.id))
                  .toList();
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: SingleChildScrollView(
                  child: ChildCard(
                    child: child,
                    colorIndex: index,
                    linkedContacts: linked,
                    onEdit: perms.canManageChildren
                        ? () => _openChildForm(context, existing: rawChild)
                        : () {},
                    onDelete: perms.canManageChildren
                        ? () => _confirmDelete(
                              context,
                              title: 'Remove ${rawChild.name}?',
                              message:
                                  'This removes the child profile from your local plan.',
                              onConfirm: () =>
                                  controller.deleteChild(rawChild.id),
                            )
                        : () {},
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContactsList(
    BuildContext context,
    List<AuthorizedContact> contacts,
    RolePermissions perms,
  ) {
    final controller = PlanScope.of(context);
    if (contacts.isEmpty) {
      return EmptyStateView(
        icon: Icons.verified_user_outlined,
        title: _query.isEmpty
            ? 'No authorized adults yet'
            : 'No matching contacts',
        message: _query.isEmpty
            ? 'Add trusted pickup adults and assign a verification codeword.'
            : 'Try clearing your search filter.',
        actionLabel: _query.isEmpty && perms.canManageContacts
            ? 'Add Contact'
            : null,
        onAction: _query.isEmpty && perms.canManageContacts
            ? () => _openContactForm(context)
            : null,
      );
    }

    final showVault = perms.canViewCodewords;
    return ListView.separated(
      itemCount: contacts.length + (showVault ? 2 : 1),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = null),
                  ),
                  ...ContactCategory.values.map(
                    (cat) => FilterChip(
                      label: Text(cat.label),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() =>
                          _selectedCategory =
                              _selectedCategory == cat ? null : cat),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OneTimePassScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.confirmation_number_outlined),
                    label: const Text('One-Time Backup Pass'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => const StatusBroadcastSheet(),
                      );
                    },
                    icon: const Icon(Icons.campaign_outlined),
                    label: const Text('Status Broadcast'),
                  ),
                ],
              ),
            ],
          );
        }
        if (showVault && index == 1) {
          return CodeWordVaultCard(canEdit: perms.canManageContacts);
        }
        final rawContact = contacts[index - (showVault ? 2 : 1)];
        final contact = perms.canViewCodewords
            ? rawContact
            : rawContact.copyWith(verificationCode: 'Protected');
        final linkedCount = controller.state.children
            .where((ch) => ch.authorizedContactIds.contains(rawContact.id))
            .length;
        return ContactCard(
          contact: contact,
          linkedChildrenCount: linkedCount,
          onEdit: perms.canManageContacts
              ? () => _openContactForm(context, existing: rawContact)
              : () {},
          onDelete: perms.canManageContacts
              ? () => _confirmDelete(
                    context,
                    title: 'Remove ${rawContact.name}?',
                    message:
                        'They will also be unlinked from any assigned child profiles.',
                    onConfirm: () => controller.deleteContact(rawContact.id),
                  )
              : () {},
        );
      },
    );
  }
}

class _PinUnlockDialog extends StatefulWidget {
  const _PinUnlockDialog({required this.onVerify});

  final bool Function(String pin) onVerify;

  @override
  State<_PinUnlockDialog> createState() => _PinUnlockDialogState();
}

class _PinUnlockDialogState extends State<_PinUnlockDialog> {
  final _pinController = TextEditingController();
  String? _pinError;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _attemptUnlock() {
    if (widget.onVerify(_pinController.text)) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _pinError = 'Incorrect PIN');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter Child Profile PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Child safety profiles are PIN-protected to prevent unauthorized edits.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => _attemptUnlock(),
            decoration: InputDecoration(
              labelText: 'PIN',
              errorText: _pinError,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _attemptUnlock,
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}
