import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../models/authorized_contact.dart';
import '../../models/child_profile.dart';

class ChildFormScreen extends StatefulWidget {
  const ChildFormScreen({
    super.key,
    this.existing,
    required this.contacts,
  });

  final ChildProfile? existing;
  final List<AuthorizedContact> contacts;

  @override
  State<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends State<ChildFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _gradeController;
  late final TextEditingController _schoolController;
  late final TextEditingController _roomController;
  late final TextEditingController _dismissalController;
  late final TextEditingController _medicalController;
  late final TextEditingController _comfortController;
  late final TextEditingController _specialController;
  late final TextEditingController _primaryRallyController;
  late final TextEditingController _backupRallyController;
  late final Set<String> _selectedContactIds;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _gradeController = TextEditingController(text: e?.ageOrGrade ?? '');
    _schoolController = TextEditingController(text: e?.schoolOrGroup ?? '');
    _roomController = TextEditingController(text: e?.roomOrGate ?? '');
    _dismissalController =
        TextEditingController(text: e?.dismissalTime ?? '3:15 PM');
    _medicalController = TextEditingController(text: e?.medicalNotes ?? '');
    _comfortController = TextEditingController(text: e?.comfortItems ?? '');
    _specialController =
        TextEditingController(text: e?.specialInstructions ?? '');
    _primaryRallyController =
        TextEditingController(text: e?.primaryRallyPoint ?? '');
    _backupRallyController =
        TextEditingController(text: e?.backupRallyPoint ?? '');
    _selectedContactIds = {...?e?.authorizedContactIds};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gradeController.dispose();
    _schoolController.dispose();
    _roomController.dispose();
    _dismissalController.dispose();
    _medicalController.dispose();
    _comfortController.dispose();
    _specialController.dispose();
    _primaryRallyController.dispose();
    _backupRallyController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final profile = ChildProfile(
      id: widget.existing?.id ??
          'ch-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      ageOrGrade: _gradeController.text.trim(),
      schoolOrGroup: _schoolController.text.trim(),
      roomOrGate: _roomController.text.trim(),
      dismissalTime: _dismissalController.text.trim().isEmpty
          ? '3:15 PM'
          : _dismissalController.text.trim(),
      medicalNotes: _medicalController.text.trim(),
      comfortItems: _comfortController.text.trim(),
      specialInstructions: _specialController.text.trim(),
      primaryRallyPoint: _primaryRallyController.text.trim(),
      backupRallyPoint: _backupRallyController.text.trim(),
      authorizedContactIds: _selectedContactIds.toList(),
      updatedAt: DateTime.now(),
    );
    Navigator.of(context).pop(profile);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Child Profile' : 'Add Child Profile'),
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
                        labelText: 'Child full name',
                        prefixIcon: Icon(Icons.child_care_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _gradeController,
                      decoration: const InputDecoration(
                        labelText: 'Age / Grade (e.g. Grade 3, Age 8)',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _schoolController,
                      decoration: const InputDecoration(
                        labelText: 'School / Community Group',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _roomController,
                      decoration: const InputDecoration(
                        labelText: 'Classroom / Dismissal Gate',
                        prefixIcon: Icon(Icons.meeting_room_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _dismissalController,
                      decoration: const InputDecoration(
                        labelText: 'Dismissal time (e.g. 3:15 PM)',
                        prefixIcon: Icon(Icons.schedule_rounded),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _comfortController,
                      decoration: const InputDecoration(
                        labelText: 'Comfort items (optional)',
                        prefixIcon: Icon(Icons.toys_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _specialController,
                      decoration: const InputDecoration(
                        labelText: 'Special pickup instructions (optional)',
                        prefixIcon: Icon(Icons.info_outline),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _primaryRallyController,
                      decoration: const InputDecoration(
                        labelText: 'Primary rally point',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _backupRallyController,
                      decoration: const InputDecoration(
                        labelText: 'Backup rally point',
                        prefixIcon: Icon(Icons.outlined_flag_rounded),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _medicalController,
                      decoration: const InputDecoration(
                        labelText: 'Allergies, medication, or comfort notes',
                        prefixIcon: Icon(Icons.medical_services_outlined),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Authorized Pickup Adults',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (widget.contacts.isEmpty)
                      Text(
                        'Add authorized contacts first to link them to this child.',
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: widget.contacts.map((contact) {
                          final selected =
                              _selectedContactIds.contains(contact.id);
                          return FilterChip(
                            label: Text(
                              '${contact.name} (${contact.relationship})',
                            ),
                            selected: selected,
                            onSelected: (value) {
                              setState(() {
                                if (value) {
                                  _selectedContactIds.add(contact.id);
                                } else {
                                  _selectedContactIds.remove(contact.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Add Child Profile',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
