import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../incident/guest_pickup_view_screen.dart';
import 'widgets/warm_horizon_backdrop.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onSignInTap,
    required this.onRegisterTap,
    required this.onOfflineEmergencyTap,
  });

  final VoidCallback onSignInTap;
  final VoidCallback onRegisterTap;
  final VoidCallback onOfflineEmergencyTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return GlassAuthCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: PickupSafeLogo(size: 68)),
          const SizedBox(height: AppSpacing.md),
          Text(
            'PickupSafe',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Every Pickup. Every Child. Every Time.',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const ChildSafetyIllustration(height: 148),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Calm, offline-ready emergency reunification for parents, guardians, schools, and trusted neighbors.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onSignInTap,
            icon: const Icon(Icons.login_rounded),
            label: const Text('Sign In'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: onRegisterTap,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Create Account'),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: onOfflineEmergencyTap,
            icon: Icon(
              Icons.health_and_safety_outlined,
              color: colorScheme.error,
              size: 18,
            ),
            label: Text(
              'Offline Emergency Access',
              style: TextStyle(
                color: colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            'View saved child profiles, codewords, and rally zones without signing in.',
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const GuestPickupViewScreen(),
                ),
              );
            },
            icon: const Icon(Icons.badge_outlined, size: 18),
            label: const Text('Guest Receiver View (Volunteers / Backup)'),
          ),
        ],
      ),
    );
  }
}
