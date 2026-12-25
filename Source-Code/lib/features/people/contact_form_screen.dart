import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../models/authorized_contact.dart';

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({
    super.key,
    this.existing,
  });

  final AuthorizedContact? existing;

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _relationshipController;
  late final TextEditingController _phoneController;
  late final TextEditingController _codeController;
  late final TextEditingController _availabilityController;
  late final TextEditingController _notesController;
  late ContactPriority _priority;
  late ContactCategory _category;
  late bool _isAuthorized;
  late bool _requiresPhotoId;

  static const _words = [
    'CEDAR',
    'MAPLE',
    'RIVER',
    'OAK',
    'AMBER',
    'HARBOR',
    'COMET',
    'PINE',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _relationshipController =
        TextEditingController(text: e?.relationship ?? '');
    _phoneController = TextEditingController(text: e?.phone ?? '');
    _codeController = TextEditingController(text: e?.verificationCode ?? '');
    _availabilityController = TextEditingController(
      text: e?.availability ?? 'Available on call',
    );
    _notesController = TextEditingController(text: e?.notes ?? '');
    _priority = e?.priority ?? ContactPriority.backup;
    _category = e?.category ?? ContactCategory.backupAdult;
    _isAuthorized = e?.isAuthorized ?? true;
    _requiresPhotoId = e?.requiresPhotoId ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationshipController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    _availabilityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _generateCode() {
    final rng = Random();
    final word = _words[rng.nextInt(_words.length)];
    final digits = 10 + rng.nextInt(90);
    setState(() => _codeController.text = '$word-$digits');
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final contact = AuthorizedContact(
      id: widget.existing?.id ??
          'cnt-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      relationship: _relationshipController.text.trim(),
      phone: _phoneController.text.trim(),
      verificationCode: _codeController.text.trim().toUpperCase(),
      priority: _priority,
      category: _category,
      availability: _availabilityController.text.trim().isEmpty
          ? 'Available on call'
          : _availabilityController.text.trim(),
      isAuthorized: _isAuthorized,
      requiresPhotoId: _requiresPhotoId,
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop(contact);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Contact' : 'Add Authorized Contact'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _relationshipController,
                      decoration: const InputDecoration(
                        labelText: 'Relationship (e.g. Father, Aunt, Neighbor)',
                        prefixIcon: Icon(Icons.people_outline),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<ContactCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Trusted Circle Category',
                        prefixIcon: Icon(Icons.group_outlined),
                      ),
                      items: ContactCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _availabilityController,
                      decoration: const InputDecoration(
                        labelText: 'Availability (e.g. Weekdays after 3 PM)',
                        prefixIcon: Icon(Icons.schedule_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile(
                      value: _isAuthorized,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Authorized for school pickup'),
                      onChanged: (v) => setState(() => _isAuthorized = v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _codeController,
                      decoration: InputDecoration(
                        labelText: 'Shared verification codeword',
                        prefixIcon: const Icon(Icons.key_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Generate codeword',
                          onPressed: _generateCode,
                          icon: const Icon(Icons.casino_outlined),
                        ),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Pickup Priority',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<ContactPriority>(
                      segments: ContactPriority.values
                          .map(
                            (p) => ButtonSegment(
                              value: p,
                              label: Text(p.label),
                            ),
                          )
                          .toList(),
                      selected: {_priority},
                      onSelectionChanged: (values) =>
                          setState(() => _priority = values.first),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Require government/work photo ID'),
                      subtitle: const Text(
                        'Recommended for every authorized pickup adult.',
                      ),
                      value: _requiresPhotoId,
                      onChanged: (v) => setState(() => _requiresPhotoId = v),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Availability or pickup notes',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Add Authorized Contact',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
