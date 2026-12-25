import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../models/authorized_contact.dart';
import '../../../models/child_profile.dart';
import '../../../models/handoff_log_entry.dart';
import '../../../models/pickup_site.dart';

class AddLogSheet extends StatefulWidget {
  const AddLogSheet({
    super.key,
    required this.children,
    required this.contacts,
    required this.sites,
  });

  final List<ChildProfile> children;
  final List<AuthorizedContact> contacts;
  final List<PickupSite> sites;

  @override
  State<AddLogSheet> createState() => _AddLogSheetState();
}

class _AddLogSheetState extends State<AddLogSheet> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  late final TextEditingController _customChildController;
  late final TextEditingController _customAdultController;
  late final TextEditingController _customSiteController;

  String? _selectedChildId;
  String? _selectedContactId;
  String? _selectedSiteId;
  bool _isDrill = true;
  bool _codeVerified = true;
  bool _idVerified = true;

  @override
  void initState() {
    super.initState();
    _selectedChildId =
        widget.children.isNotEmpty ? widget.children.first.id : null;
    _selectedContactId =
        widget.contacts.isNotEmpty ? widget.contacts.first.id : null;
    _selectedSiteId = widget.sites.isNotEmpty
        ? widget.sites
            .firstWhere((s) => s.isPrimary, orElse: () => widget.sites.first)
            .id
        : null;
    _customChildController = TextEditingController();
    _customAdultController = TextEditingController();
    _customSiteController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _customChildController.dispose();
    _customAdultController.dispose();
    _customSiteController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final child = widget.children
        .where((c) => c.id == _selectedChildId)
        .firstOrNull;
    final contact = widget.contacts
        .where((c) => c.id == _selectedContactId)
        .firstOrNull;
    final site =
        widget.sites.where((s) => s.id == _selectedSiteId).firstOrNull;

    final entry = HandoffLogEntry(
      id: 'log-${DateTime.now().microsecondsSinceEpoch}',
      childId: child?.id ?? 'custom',
      childName: child?.name ?? _customChildController.text.trim(),
      contactId: contact?.id,
      pickedUpByName: contact?.name ?? _customAdultController.text.trim(),
      siteName: site?.name ?? _customSiteController.text.trim(),
      codeVerified: _codeVerified,
      idVerified: _idVerified,
      isDrill: _isDrill,
      timestamp: DateTime.now(),
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Log Pickup Handoff',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.event_available_outlined),
                    label: Text('Practice Drill'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.warning_amber_rounded),
                    label: Text('Real Incident'),
                  ),
                ],
                selected: {_isDrill},
                onSelectionChanged: (values) =>
                    setState(() => _isDrill = values.first),
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.children.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _selectedChildId,
                  decoration: const InputDecoration(
                    labelText: 'Child',
                    prefixIcon: Icon(Icons.child_care_outlined),
                  ),
                  items: widget.children
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedChildId = v),
                )
              else
                TextFormField(
                  controller: _customChildController,
                  decoration: const InputDecoration(
                    labelText: 'Child name',
                    prefixIcon: Icon(Icons.child_care_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: AppSpacing.sm + 4),
              if (widget.contacts.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _selectedContactId,
                  decoration: const InputDecoration(
                    labelText: 'Picked up by',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  items: widget.contacts
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.name} (${c.relationship})'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedContactId = v),
                )
              else
                TextFormField(
                  controller: _customAdultController,
                  decoration: const InputDecoration(
                    labelText: 'Adult name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: AppSpacing.sm + 4),
              if (widget.sites.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _selectedSiteId,
                  decoration: const InputDecoration(
                    labelText: 'Pickup site',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  items: widget.sites
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedSiteId = v),
                )
              else
                TextFormField(
                  controller: _customSiteController,
                  decoration: const InputDecoration(
                    labelText: 'Site name',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: AppSpacing.sm),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Verification codeword confirmed'),
                value: _codeVerified,
                onChanged: (v) => setState(() => _codeVerified = v ?? false),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Photo ID checked by staff/guardian'),
                value: _idVerified,
                onChanged: (v) => setState(() => _idVerified = v ?? false),
              ),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Handoff notes (optional)',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save Handoff Log'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
