import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/pickup_plan_state.dart';
import '../../state/plan_scope.dart';

class ReunitedConfirmationScreen extends StatefulWidget {
  const ReunitedConfirmationScreen({super.key});

  @override
  State<ReunitedConfirmationScreen> createState() =>
      _ReunitedConfirmationScreenState();
}

class _ReunitedConfirmationScreenState
    extends State<ReunitedConfirmationScreen> {
  late final TextEditingController _notesController;
  bool _notifiedCircle = false;
  late final DateTime _completedAt;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _completedAt = DateTime.now();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _notesController = TextEditingController(
        text: PlanScope.of(context).state.postIncidentNotes,
      );
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _notifyCircle() async {
    final controller = PlanScope.of(context);
    await controller.completeResponseStep('resp_5');
    if (!mounted) return;
    setState(() => _notifiedCircle = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All-Clear update ready for your trusted circle'),
      ),
    );
  }

  Future<void> _saveNotes() async {
    final controller = PlanScope.of(context);
    await controller.saveReunionNotes(_notesController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post-incident notes saved offline')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;

    return WarmHorizonSurface(
      overrideMode: SafetyMode.allClear,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'All Clear · Reunited',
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
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: colors.readyContainer,
                            foregroundColor: colors.onReadyContainer,
                            child: const Icon(Icons.verified_rounded, size: 38),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Child Safely Reunited',
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Pickup completed at ${DateFormatters.dateTime(_completedAt)}. Take a moment to notify your trusted circle and record any helpful notes.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.ready,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _notifyCircle,
                            icon: Icon(
                              _notifiedCircle
                                  ? Icons.check_circle_rounded
                                  : Icons.campaign_outlined,
                            ),
                            label: Text(
                              _notifiedCircle
                                  ? 'Trusted Circle Notified'
                                  : 'Notify Trusted Circle',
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
                            'Post-Incident Notes',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText:
                                  'What worked well? Any gate or contact updates needed?',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: _saveNotes,
                              icon: const Icon(Icons.save_outlined),
                              label: const Text('Save Notes'),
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
        ),
      ),
    );
  }
}
