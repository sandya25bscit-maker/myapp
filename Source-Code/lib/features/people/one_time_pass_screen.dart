import 'package:material_ui/material_ui.dart';

import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/auth_user.dart';
import '../../models/one_time_pass.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';

class OneTimePassScreen extends StatefulWidget {
  const OneTimePassScreen({super.key});

  @override
  State<OneTimePassScreen> createState() => _OneTimePassScreenState();
}

class _OneTimePassScreenState extends State<OneTimePassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _adultNameController = TextEditingController();
  final _adultPhoneController = TextEditingController();
  int _validHours = 4;
  String? _selectedChildId;

  @override
  void dispose() {
    _adultNameController.dispose();
    _adultPhoneController.dispose();
    super.dispose();
  }

  Future<void> _issuePass() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = PlanScope.of(context);
    final children = controller.state.children;
    final child = children.where((c) => c.id == _selectedChildId).firstOrNull ??
        (children.isNotEmpty ? children.first : null);
    final firstNameOnly = child != null
        ? child.name.trim().split(RegExp(r'\s+')).first
        : 'Child';

    final now = DateTime.now();
    await controller.createOneTimePass(
      OneTimePass(
        id: 'otp_${now.microsecondsSinceEpoch}',
        adultName: _adultNameController.text.trim(),
        adultPhone: _adultPhoneController.text.trim(),
        childId: child?.id ?? 'child_ref',
        childLabel: firstNameOnly,
        pickupDate: now,
        expiresAt: now.add(Duration(hours: _validHours)),
        isVerified: true,
      ),
    );
    _adultNameController.clear();
    _adultPhoneController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('One-Time Backup Pass issued (auto-expires after pickup)'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final state = controller.state;
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);
    final passes = state.oneTimePasses;
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'One-Time Backup Pass',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (perms.canManageContacts)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Authorize Single-Event Pickup',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Private child details and public QR links are never exposed. Pass expires automatically after pickup or expiry time.',
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _adultNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Authorized adult name',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 2)
                                          ? 'Enter adult full name'
                                          : null,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextFormField(
                                  controller: _adultPhoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    labelText: 'Adult mobile number',
                                    prefixIcon: Icon(Icons.phone_outlined),
                                  ),
                                  validator: (v) {
                                    final digits = (v ?? '')
                                        .replaceAll(RegExp(r'[^0-9]'), '');
                                    return digits.length < 7
                                        ? 'Enter a valid mobile number'
                                        : null;
                                  },
                                ),
                                if (state.children.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  DropdownButtonFormField<String>(
                                    initialValue: _selectedChildId ??
                                        state.children.first.id,
                                    decoration: const InputDecoration(
                                      labelText: 'Child reference',
                                    ),
                                    items: state.children
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c.id,
                                            child: Text(
                                              c.name.split(' ').first,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => _selectedChildId = v),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: 8,
                                  children: [2, 4, 8].map((hrs) {
                                    return ChoiceChip(
                                      label: Text('Expires in ${hrs}h'),
                                      selected: _validHours == hrs,
                                      onSelected: (_) =>
                                          setState(() => _validHours = hrs),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                FilledButton.icon(
                                  onPressed: _issuePass,
                                  icon: const Icon(Icons.verified_user_outlined),
                                  label: const Text('Issue One-Time Pass'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Issued Passes (${passes.length})',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (passes.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            'No single-event passes issued yet.',
                          ),
                        ),
                      )
                    else
                      ...passes.map((pass) {
                        final expired = pass.isExpiredAt();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${pass.adultName} · Child: ${pass.childLabel}',
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      Chip(
                                        label: Text(pass.statusLabel()),
                                        backgroundColor: expired
                                            ? colors.warningContainer
                                            : colors.readyContainer,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pickup: ${DateFormatters.shortDate(pass.pickupDate)} · Expires: ${DateFormatters.dateTime(pass.expiresAt)}',
                                    style: textTheme.bodySmall,
                                  ),
                                  if (!expired && perms.canManageContacts) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        FilledButton.tonal(
                                          onPressed: () => controller
                                              .markOneTimePassUsed(pass.id),
                                          child: const Text('Mark Picked Up'),
                                        ),
                                        TextButton(
                                          onPressed: () => controller
                                              .revokeOneTimePass(pass.id),
                                          child: const Text('Revoke'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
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
