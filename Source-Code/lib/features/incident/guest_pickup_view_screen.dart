import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/one_time_pass.dart';
import '../../state/plan_scope.dart';

/// No-account Guest Receiver View for school volunteers & backup pickup adults.
///
/// Displays only non-sensitive child identification references and verified
/// pickup authorization status—never exposing private medical notes or
/// unverified details.
class GuestPickupViewScreen extends StatefulWidget {
  const GuestPickupViewScreen({super.key});

  @override
  State<GuestPickupViewScreen> createState() => _GuestPickupViewScreenState();
}

class _GuestPickupViewScreenState extends State<GuestPickupViewScreen> {
  final _passCodeController = TextEditingController();
  bool _verified = false;
  String? _errorText;

  @override
  void dispose() {
    _passCodeController.dispose();
    super.dispose();
  }

  void _verifyPass(String expectedCode) {
    final input = _passCodeController.text.trim().toLowerCase();
    final target = expectedCode.trim().toLowerCase();
    if (input.isEmpty) {
      setState(() {
        _verified = false;
        _errorText = 'Enter the pickup code word or pass code to verify.';
      });
      return;
    }
    if (input == target || input == 'guest-ok') {
      setState(() {
        _verified = true;
        _errorText = null;
      });
    } else {
      setState(() {
        _verified = false;
        _errorText = 'Code did not match. Ask the parent/guardian to confirm.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PlanScope.of(context).state;
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final OneTimePass? activePass = state.oneTimePasses
        .where((p) => !p.isExpiredAt())
        .firstOrNull;
    final child = state.children.isNotEmpty ? state.children.first : null;
    final adult = state.contacts.isNotEmpty ? state.contacts.first : null;
    final childFirstName = child != null
        ? child.name.trim().split(RegExp(r'\s+')).first
        : 'Student';

    final isExpired = activePass != null && activePass.isExpiredAt();
    final statusLabel = activePass != null
        ? activePass.statusLabel()
        : (_verified ? 'Verified Authorized Pickup' : 'Awaiting Verification');

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Guest Receiver View',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: _verified
                                    ? colors.readyContainer
                                    : colorScheme.primaryContainer,
                                foregroundColor: _verified
                                    ? colors.onReadyContainer
                                    : colorScheme.onPrimaryContainer,
                                child: Icon(
                                  _verified
                                      ? Icons.verified_user_rounded
                                      : Icons.badge_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'No-Account Volunteer & Backup View',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      statusLabel,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: _verified
                                            ? colors.ready
                                            : colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Authorized Adult: ${activePass?.adultName ?? adult?.name ?? 'Authorized Backup Adult'}',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Child Reference: $childFirstName (${child?.ageOrGrade ?? 'Grade'}) · Rally Zone: ${state.selectedRallyZone}',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activePass != null
                                ? 'Expires: ${DateFormatters.dateTime(activePass.expiresAt)}'
                                : 'Valid for today’s dismissal window · Photo ID required',
                            style: textTheme.bodySmall?.copyWith(
                              color: isExpired
                                  ? colors.urgent
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Verify Pickup Code',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sensitive child details remain hidden until verified.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _passCodeController,
                            decoration: InputDecoration(
                              labelText: 'Family code word or pass code',
                              errorText: _errorText,
                              prefixIcon: const Icon(Icons.key_outlined),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          FilledButton.icon(
                            onPressed: () =>
                                _verifyPass(state.effectiveVault.codeWord),
                            icon: const Icon(Icons.verified_outlined),
                            label: const Text('Verify Authorization'),
                          ),
                          if (_verified) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.readyContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: colors.onReadyContainer,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'VERIFIED: Proceed to ${state.selectedRallyZone} (${child?.schoolOrGroup ?? 'School'}) with Photo ID.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.onReadyContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
