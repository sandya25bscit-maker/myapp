import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../models/authorized_contact.dart';
import '../../models/child_profile.dart';
import '../../models/pickup_plan_state.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';
import 'widgets/warm_horizon_backdrop.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 4;
  static const List<String> _suggestedPhrases = [
    'SUNRISE OTTER',
    'CEDAR HARBOR',
    'MAPLE LANTERN',
  ];

  int _step = 0;
  bool _previewIncident = true;

  final _childNameController = TextEditingController();
  final _schoolController = TextEditingController();
  final _gradeController = TextEditingController();
  final _gateController = TextEditingController();
  final _phraseController = TextEditingController(text: 'SUNRISE OTTER');

  @override
  void dispose() {
    _childNameController.dispose();
    _schoolController.dispose();
    _gradeController.dispose();
    _gateController.dispose();
    _phraseController.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentStep() async {
    final plan = PlanScope.of(context);
    if (_step == 0) {
      final name = _childNameController.text.trim();
      if (name.isNotEmpty) {
        final contactIds = plan.state.contacts.isNotEmpty
            ? [plan.state.contacts.first.id]
            : const <String>[];
        await plan.upsertChild(
          ChildProfile(
            id: 'child_onboard_${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            ageOrGrade: _gradeController.text.trim().isEmpty
                ? 'Grade 3'
                : _gradeController.text.trim(),
            schoolOrGroup: _schoolController.text.trim().isEmpty
                ? 'Oakridge Elementary'
                : _schoolController.text.trim(),
            roomOrGate: _gateController.text.trim().isEmpty
                ? 'North Gate'
                : _gateController.text.trim(),
            medicalNotes: 'No allergies noted',
            authorizedContactIds: contactIds,
            updatedAt: DateTime.now(),
          ),
        );
      }
    } else if (_step == 1) {
      final phrase = _phraseController.text.trim().toUpperCase();
      if (phrase.isNotEmpty) {
        if (plan.state.contacts.isNotEmpty) {
          final first = plan.state.contacts.first;
          await plan.upsertContact(
            first.copyWith(verificationCode: phrase),
          );
        } else {
          final user = AuthScope.of(context).currentUser;
          await plan.upsertContact(
            AuthorizedContact(
              id: 'contact_onboard_${DateTime.now().millisecondsSinceEpoch}',
              name: user?.fullName ?? 'Primary Guardian',
              relationship: user?.role.label ?? 'Parent/Guardian',
              phone: user?.mobile ?? '(555) 010-1234',
              verificationCode: phrase,
              priority: ContactPriority.primary,
            ),
          );
        }
      }
    }
  }

  Future<void> _next() async {
    await _saveCurrentStep();
    if (!mounted) return;
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
    } else {
      await AuthScope.of(context).completeOnboarding();
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  Future<void> _skip() async {
    await AuthScope.of(context).completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    final plan = PlanScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.pickupColors;

    return Scaffold(
      body: WarmHorizonBackdrop(
        child: GlassAuthCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const PickupSafeLogo(size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user != null
                              ? 'Welcome, ${user.fullName}'
                              : 'Welcome to PickupSafe',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Step ${_step + 1} of $_totalSteps · Quick Setup',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _skip,
                    child: const Text('Skip'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_step + 1) / _totalSteps,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: switch (_step) {
                  0 => _buildStep1ChildProfile(textTheme),
                  1 => _buildStep2SecretPhrase(textTheme, colorScheme),
                  2 => _buildStep3Theme(plan, textTheme),
                  _ => _buildStep4IncidentPreview(
                      plan,
                      textTheme,
                      colors,
                    ),
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _back,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Back'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _next,
                      icon: Icon(
                        _step == _totalSteps - 1
                            ? Icons.check_circle_outline_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _step == _totalSteps - 1
                            ? 'Finish & Open Home'
                            : 'Continue',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1ChildProfile(TextTheme textTheme) {
    return Column(
      key: const ValueKey('step_0'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '1. Build First Child Pickup Profile',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Add your first child so authorized adults know where to meet them.',
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _childNameController,
          decoration: const InputDecoration(
            labelText: 'Child full name',
            hintText: 'e.g., Maya Chen',
            prefixIcon: Icon(Icons.child_care_outlined),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _schoolController,
          decoration: const InputDecoration(
            labelText: 'School or program',
            hintText: 'e.g., Oakridge Elementary',
            prefixIcon: Icon(Icons.school_outlined),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _gradeController,
                decoration: const InputDecoration(
                  labelText: 'Age / Grade',
                  hintText: 'Grade 3',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TextField(
                controller: _gateController,
                decoration: const InputDecoration(
                  labelText: 'Pickup gate',
                  hintText: 'North Gate',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2SecretPhrase(
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Column(
      key: const ValueKey('step_1'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '2. Choose a Secret Pickup Phrase',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Only trusted pickup adults and school staff should know this phrase.',
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _phraseController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Secret pickup phrase',
            prefixIcon: Icon(Icons.key_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _suggestedPhrases.map((phrase) {
            return ActionChip(
              label: Text(phrase),
              onPressed: () {
                setState(() => _phraseController.text = phrase);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        Text(
          'Tip: Rotate your phrase after any drill or real pickup.',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Theme(dynamic plan, TextTheme textTheme) {
    final current = plan.themeMode as ThemeMode;
    final activeCalming = plan.calmingTheme as CalmingTheme;
    return Column(
      key: const ValueKey('step_2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '3. Select Background Theme',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pick the calming palette and mode that feels clearest for your family.',
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CalmingTheme.values.map((theme) {
            return ChoiceChip(
              label: Text(theme.label),
              selected: theme == activeCalming,
              onSelected: (_) => plan.setCalmingTheme(theme),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.light,
              icon: Icon(Icons.wb_sunny_outlined),
              label: Text('Day'),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              icon: Icon(Icons.nights_stay_outlined),
              label: Text('Dusk'),
            ),
            ButtonSegment(
              value: ThemeMode.system,
              icon: Icon(Icons.brightness_auto_outlined),
              label: Text('Auto'),
            ),
          ],
          selected: {current},
          onSelectionChanged: (values) {
            plan.setThemeMode(values.first);
          },
        ),
      ],
    );
  }

  Widget _buildStep4IncidentPreview(
    dynamic plan,
    TextTheme textTheme,
    PickupColors colors,
  ) {
    final childName = _childNameController.text.trim().isNotEmpty
        ? _childNameController.text.trim()
        : (plan.state.children.isNotEmpty
            ? plan.state.children.first.name as String
            : 'Your Child');
    final phrase = _phraseController.text.trim().isNotEmpty
        ? _phraseController.text.trim().toUpperCase()
        : 'SUNRISE OTTER';

    return Column(
      key: const ValueKey('step_3'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '4. Preview Active Incident Mode',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'See how PickupSafe switches to high-contrast emergency guidance.',
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          value: _previewIncident,
          contentPadding: EdgeInsets.zero,
          title: const Text('Preview Active Incident Banner'),
          onChanged: (value) => setState(() => _previewIncident = value),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _previewIncident
                ? colors.urgentContainer
                : colors.readyContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _previewIncident
                        ? Icons.warning_amber_rounded
                        : Icons.verified_user_outlined,
                    color: _previewIncident
                        ? colors.onUrgentContainer
                        : colors.onReadyContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _previewIncident
                          ? 'INCIDENT MODE PREVIEW'
                          : 'PREPARE MODE STANDBY',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _previewIncident
                            ? colors.onUrgentContainer
                            : colors.onReadyContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Child: $childName · Phrase: $phrase',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _previewIncident
                      ? colors.onUrgentContainer
                      : colors.onReadyContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
