import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/pickup_plan_state.dart';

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
    final score = breakdown.totalScore;

    final Color statusColor;
    final String statusLabel;
    if (score >= 80) {
      statusColor = colors.ready;
      statusLabel = 'Well Prepared';
    } else if (score >= 50) {
      statusColor = colors.warning;
      statusLabel = 'In Progress';
    } else {
      statusColor = colors.urgent;
      statusLabel = 'Needs Attention';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 520;
            final gauge = SizedBox(
              width: 112,
              height: 112,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: score / 100,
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
                  'Complete each area below so your group can coordinate smoothly during an emergency pickup.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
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
