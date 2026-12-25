import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/authorized_contact.dart';
import '../../models/child_profile.dart';
import '../../state/plan_scope.dart';
import 'child_form_screen.dart';
import 'contact_form_screen.dart';
import 'widgets/child_card.dart';
import 'widgets/contact_card.dart';

enum _PeopleTab { children, contacts }

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  _PeopleTab _tab = _PeopleTab.children;
  String _query = '';

  Future<void> _openChildForm(
    BuildContext context, {
    ChildProfile? existing,
  }) async {
    final controller = PlanScope.of(context);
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

                  final addButton = FilledButton.icon(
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
                  );

                  if (constraints.maxWidth >= 560) {
                    return Row(
                      children: [
                        Expanded(child: switcher),
                        const SizedBox(width: AppSpacing.sm),
                        addButton,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      switcher,
                      const SizedBox(height: AppSpacing.sm),
                      addButton,
                    ],
                  );
                },
              ),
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
                    ? _buildChildrenList(context, filteredChildren)
                    : _buildContactsList(context, filteredContacts),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChildrenList(BuildContext context, List<ChildProfile> children) {
    final controller = PlanScope.of(context);
    if (children.isEmpty) {
      return EmptyStateView(
        icon: Icons.child_care_outlined,
        title: _query.isEmpty ? 'No children added yet' : 'No matching children',
        message: _query.isEmpty
            ? 'Add each child’s classroom, dismissal gate, and medical notes.'
            : 'Try clearing your search filter.',
        actionLabel: _query.isEmpty ? 'Add Child' : null,
        onAction: _query.isEmpty ? () => _openChildForm(context) : null,
      );
    }

    return ListView.separated(
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
      itemBuilder: (context, index) {
        final child = children[index];
        final linked = controller.state.contacts
            .where((cnt) => child.authorizedContactIds.contains(cnt.id))
            .toList();
        return ChildCard(
          child: child,
          linkedContacts: linked,
          onEdit: () => _openChildForm(context, existing: child),
          onDelete: () => _confirmDelete(
            context,
            title: 'Remove ${child.name}?',
            message: 'This removes the child profile from your local plan.',
            onConfirm: () => controller.deleteChild(child.id),
          ),
        );
      },
    );
  }

  Widget _buildContactsList(
    BuildContext context,
    List<AuthorizedContact> contacts,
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
        actionLabel: _query.isEmpty ? 'Add Contact' : null,
        onAction: _query.isEmpty ? () => _openContactForm(context) : null,
      );
    }

    return ListView.separated(
      itemCount: contacts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
      itemBuilder: (context, index) {
        final contact = contacts[index];
        final linkedCount = controller.state.children
            .where((ch) => ch.authorizedContactIds.contains(contact.id))
            .length;
        return ContactCard(
          contact: contact,
          linkedChildrenCount: linkedCount,
          onEdit: () => _openContactForm(context, existing: contact),
          onDelete: () => _confirmDelete(
            context,
            title: 'Remove ${contact.name}?',
            message:
                'They will also be unlinked from any assigned child profiles.',
            onConfirm: () => controller.deleteContact(contact.id),
          ),
        );
      },
    );
  }
}
