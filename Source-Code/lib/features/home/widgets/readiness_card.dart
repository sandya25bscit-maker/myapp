import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/authorized_contact.dart';
import '../../../models/pickup_plan_state.dart';
import '../../../state/plan_scope.dart';

class ReadinessCard extends StatelessWidget {
  const ReadinessCard({
    super.key,
    required this.breakdown,
  });

  final ReadinessBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;
    final state = PlanScope.maybeOf(context)?.state;
    final score = breakdown.totalScore;

    final Color statusColor;
    final String statusLabel;
    final String achievementMessage;
    if (score >= 80) {
      statusColor = colors.ready;
      statusLabel = 'Well Prepared';
      achievementMessage =
          'Your family pickup plan is strong and ready for action.';
    } else if (score >= 50) {
      statusColor = colors.warning;
      statusLabel = 'In Progress';
      achievementMessage =
          'Great momentum — complete the remaining milestones below.';
    } else {
      statusColor = colors.urgent;
      statusLabel = 'Needs Attention';
      achievementMessage =
          'Start with one primary adult and a verified rally location.';
    }

    final hasPrimaryAdult = state?.contacts
            .any((c) => c.priority == ContactPriority.primary) ??
        breakdown.peopleScore >= 10;
    final hasBackupAdults = (state?.contacts
                .where((c) => c.priority != ContactPriority.primary)
                .length ??
            0) >
        0;
    final hasVerifiedSites = breakdown.sitesScore >= 20;
    final hasSavedCard = state?.emergencyCardSaved ?? false;
    final hasPracticeDrill = breakdown.drillScore > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 520;
            final gauge = TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: score / 100),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, animatedValue, _) {
                return Container(
                  width: 118,
                  height: 118,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.24),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: animatedValue,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        color: statusColor,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$score%',
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              'Ready',
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );

            final rows = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Readiness Score · $statusLabel',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  achievementMessage,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MilestoneChip(
                      label: 'Primary adult',
                      done: hasPrimaryAdult,
                      readyColor: colors.ready,
                    ),
                    _MilestoneChip(
                      label: 'Backup adults',
                      done: hasBackupAdults,
                      readyColor: colors.ready,
                    ),
                    _MilestoneChip(
                      label: 'Rally locations',
                      done: hasVerifiedSites,
                      readyColor: colors.ready,
                    ),
                    _MilestoneChip(
                      label: 'Offline card',
                      done: hasSavedCard,
                      readyColor: colors.ready,
                    ),
                    _MilestoneChip(
                      label: '60s drill',
                      done: hasPracticeDrill,
                      readyColor: colors.ready,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _BreakdownRow(
                  label: 'People & verification codes',
                  score: breakdown.peopleScore,
                  maxScore: 30,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.sm),
                _BreakdownRow(
                  label: 'Primary & backup pickup sites',
                  score: breakdown.sitesScore,
                  maxScore: 20,
                  color: colorScheme.secondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                _BreakdownRow(
                  label:
                      'Before-incident checklist (${breakdown.beforeCompleted}/${breakdown.beforeTotal})',
                  score: breakdown.checklistScore,
                  maxScore: 35,
                  color: statusColor,
                ),
                const SizedBox(height: AppSpacing.sm),
                _BreakdownRow(
                  label: 'Practice drill logged',
                  score: breakdown.drillScore,
                  maxScore: 15,
                  color: colors.ready,
                ),
              ],
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  gauge,
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: rows),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: gauge),
                const SizedBox(height: AppSpacing.md),
                rows,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.score,
    required this.maxScore,
    required this.color,
  });

  final String label;
  final int score;
  final int maxScore;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ratio = maxScore == 0 ? 0.0 : (score / maxScore).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '$score/$maxScore',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: colorScheme.surfaceContainerHighest,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  const _MilestoneChip({
    required this.label,
    required this.done,
    required this.readyColor,
  });

  final String label;
  final bool done;
  final Color readyColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: done
            ? readyColor.withValues(alpha: 0.16)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 14,
            color: done ? readyColor : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: done ? readyColor : colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
