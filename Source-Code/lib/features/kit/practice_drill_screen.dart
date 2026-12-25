import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../models/handoff_log_entry.dart';
import '../../state/plan_scope.dart';

class PracticeDrillScreen extends StatefulWidget {
  const PracticeDrillScreen({super.key});

  @override
  State<PracticeDrillScreen> createState() => _PracticeDrillScreenState();
}

class _PracticeDrillScreenState extends State<PracticeDrillScreen> {
  static const int _initialSeconds = 60;
  static const List<String> _scenarios = [
    'Rainy Day Early Dismissal',
    'After-School Club Pickup',
    'Bus Route Delay',
  ];

  Timer? _timer;
  int _secondsRemaining = _initialSeconds;
  int _step = 0;
  String _selectedScenario = _scenarios.first;
  String? _selectedAdult;
  String? _selectedSite;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining > 0 && !_completed) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _finishDrill() async {
    _timer?.cancel();
    final controller = PlanScope.of(context);
    final state = controller.state;
    final child = state.children.isNotEmpty ? state.children.first : null;
    final childId = child?.id ?? 'drill_child';
    final childName = child?.name ?? 'Child Profile';
    final adultName = _selectedAdult ??
        (state.contacts.isNotEmpty
            ? state.contacts.first.name
            : 'Backup Adult');
    final siteName =
        _selectedSite ?? state.primarySite?.name ?? 'Primary Rally Zone';

    await controller.addLogEntry(
      HandoffLogEntry(
        id: 'drill_${DateTime.now().microsecondsSinceEpoch}',
        childId: childId,
        timestamp: DateTime.now(),
        childName: childName,
        pickedUpByName: adultName,
        siteName: siteName,
        codeVerified: true,
        idVerified: true,
        notes:
            '60s Practice Drill ($_selectedScenario) completed in ${_initialSeconds - _secondsRemaining}s.',
        isDrill: true,
      ),
    );
    if (!mounted) return;
    setState(() => _completed = true);
  }

  String _improvementTip() {
    final state = PlanScope.of(context).state;
    if (state.sites.length < 2) {
      return 'Add one backup off-campus rally site in Kit > Rally Sites.';
    }
    if (!state.emergencyCardSaved) {
      return 'Save your Printable Fridge & Backpack Card so it works with zero battery.';
    }
    if (state.effectiveVault.practiceCount == 0) {
      return 'Practice saying your secret code word out loud with your child.';
    }
    return 'Great readiness! Schedule your next 60-second check-in next month.';
  }

  @override
  Widget build(BuildContext context) {
    final state = PlanScope.of(context).state;
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final contacts = state.contacts;
    final sites = state.sites;
    final progress = _completed ? 1.0 : (_step + 1) / 3;

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            '60-Second Practice Drill',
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
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: colors.readyContainer,
                            foregroundColor: colors.onReadyContainer,
                            child: Text(
                              '${_secondsRemaining}s',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _completed
                                      ? 'Practice Complete!'
                                      : 'Calm Check-In · Step ${_step + 1} of 3',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_completed)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.verified_rounded, color: colors.ready),
                                const SizedBox(width: 8),
                                Text(
                                  'Drill Summary',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Scenario: $_selectedScenario'),
                            Text(
                              'Assigned Adult: ${_selectedAdult ?? (contacts.isNotEmpty ? contacts.first.name : 'Primary Guardian')}',
                            ),
                            Text(
                              'Rally Point: ${_selectedSite ?? state.primarySite?.name ?? 'Primary Gate'}',
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer
                                    .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.lightbulb_outline, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Next small improvement: ${_improvementTip()}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            FilledButton.icon(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Done'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: switch (_step) {
                          0 => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '1. Choose a calm scenario & locate your plan',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _scenarios.map((s) {
                                    return ChoiceChip(
                                      label: Text(s),
                                      selected: s == _selectedScenario,
                                      onSelected: (_) => setState(
                                          () => _selectedScenario = s),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Child: ${state.children.isNotEmpty ? state.children.first.name : 'Sample Child'} · Gate: ${state.children.isNotEmpty ? state.children.first.roomOrGate : 'Main Gate'}',
                                ),
                                const SizedBox(height: AppSpacing.md),
                                FilledButton(
                                  onPressed: () => setState(() => _step = 1),
                                  child: const Text('Next: Assign Backup Adult'),
                                ),
                              ],
                            ),
                          1 => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '2. Practice assigning a backup pickup adult',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: (contacts.isEmpty
                                          ? ['Primary Guardian']
                                          : contacts.map((c) => c.name))
                                      .map((name) {
                                    final selected = (_selectedAdult ??
                                            (contacts.isNotEmpty
                                                ? contacts.first.name
                                                : 'Primary Guardian')) ==
                                        name;
                                    return ChoiceChip(
                                      label: Text(name),
                                      selected: selected,
                                      onSelected: (_) =>
                                          setState(() => _selectedAdult = name),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                FilledButton(
                                  onPressed: () => setState(() => _step = 2),
                                  child: const Text('Next: Confirm Rally Point'),
                                ),
                              ],
                            ),
                          _ => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '3. Identify the approved rally point',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: (sites.isEmpty
                                          ? ['Primary Gate']
                                          : sites.map((s) => s.name))
                                      .map((name) {
                                    final selected = (_selectedSite ??
                                            state.primarySite?.name ??
                                            'Primary Gate') ==
                                        name;
                                    return ChoiceChip(
                                      label: Text(name),
                                      selected: selected,
                                      onSelected: (_) =>
                                          setState(() => _selectedSite = name),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                FilledButton.icon(
                                  onPressed: _finishDrill,
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text('Complete 60s Drill'),
                                ),
                              ],
                            ),
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
