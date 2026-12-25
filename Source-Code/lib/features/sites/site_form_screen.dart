import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../models/pickup_site.dart';

class SiteFormScreen extends StatefulWidget {
  const SiteFormScreen({super.key, this.existing});

  final PickupSite? existing;

  @override
  State<SiteFormScreen> createState() => _SiteFormScreenState();
}

class _SiteFormScreenState extends State<SiteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _directionsController;
  late final TextEditingController _phoneController;
  late SiteType _type;
  late bool _isPrimary;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _addressController = TextEditingController(text: e?.address ?? '');
    _directionsController = TextEditingController(text: e?.directions ?? '');
    _phoneController = TextEditingController(text: e?.contactPhone ?? '');
    _type = e?.type ?? SiteType.backupReunification;
    _isPrimary = e?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _directionsController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final site = PickupSite(
      id: widget.existing?.id ??
          'site-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      type: _type,
      address: _addressController.text.trim(),
      directions: _directionsController.text.trim(),
      contactPhone: _phoneController.text.trim(),
      isPrimary: _isPrimary,
    );
    Navigator.of(context).pop(site);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Pickup Site' : 'Add Pickup Site'),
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
                        labelText: 'Site name (e.g. Oakridge East Gate)',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<SiteType>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Site type',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: SiteType.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _type = value);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Street address or landmark',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _directionsController,
                      decoration: const InputDecoration(
                        labelText: 'Gate, parking, and check-in instructions',
                        prefixIcon: Icon(Icons.directions_outlined),
                      ),
                      maxLines: 3,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Site contact phone (optional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Use as primary pickup site'),
                      subtitle: const Text(
                        'Only one site is marked primary at a time.',
                      ),
                      value: _isPrimary,
                      onChanged: (v) => setState(() => _isPrimary = v),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(isEditing ? 'Save Changes' : 'Add Site'),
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
