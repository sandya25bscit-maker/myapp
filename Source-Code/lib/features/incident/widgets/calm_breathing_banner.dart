import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

class CalmBreathingBanner extends StatefulWidget {
  const CalmBreathingBanner({super.key});

  @override
  State<CalmBreathingBanner> createState() => _CalmBreathingBannerState();
}

class _CalmBreathingBannerState extends State<CalmBreathingBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.spa_outlined, color: colors.ready),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '4-Second Calm Reset',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _toggle,
                  child: Text(_expanded ? 'Hide' : 'Start Reset'),
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: AppSpacing.sm),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = Curves.easeInOut.transform(_controller.value);
                  final inhale = _controller.status == AnimationStatus.forward;
                  final ringSize = 68 + (t * 24);
                  return Row(
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Center(
                          child: Container(
                            width: ringSize,
                            height: ringSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.ready.withValues(alpha: 0.16),
                              border: Border.all(
                                color: colors.ready,
                                width: 3,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                inhale ? 'IN' : 'OUT',
                                style: TextStyle(
                                  color: colors.ready,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              inhale
                                  ? 'Breathe in gently (4s)'
                                  : 'Breathe out slowly (4s)',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Take one steady breath before checking your next pickup step.',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
