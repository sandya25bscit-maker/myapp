import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/pickup_plan_state.dart';
import '../../state/plan_scope.dart';

class GuardianHandoffPassScreen extends StatefulWidget {
  const GuardianHandoffPassScreen({super.key});

  @override
  State<GuardianHandoffPassScreen> createState() =>
      _GuardianHandoffPassScreenState();
}

class _GuardianHandoffPassScreenState extends State<GuardianHandoffPassScreen> {
  bool _revealCode = true;

  @override
  Widget build(BuildContext context) {
    final state = PlanScope.of(context).state;
    final child = state.children.isNotEmpty ? state.children.first : null;
    final adult = state.contacts.isNotEmpty ? state.contacts.first : null;
    final vault = state.effectiveVault;
    final nowLabel = DateFormatters.dateTime(DateTime.now());
    final textTheme = Theme.of(context).textTheme;

    return WarmHorizonSurface(
      overrideMode: SafetyMode.incident,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: const Text(
            'Guardian Handoff Pass',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1D3557), Color(0xFF0F766E)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A9D8F),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'VERIFIED AUTHORIZED PICKUP',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CHILD PROFILE',
                                style: TextStyle(
                                  color: Color(0xFFA7F3D0),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                child?.name ?? 'Child Profile',
                                style: textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${child?.ageOrGrade ?? 'Grade'} · ${child?.schoolOrGroup ?? 'School'}',
                                style: const TextStyle(
                                  color: Color(0xFFE0F7F4),
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Gate: ${child?.roomOrGate ?? 'Primary Gate'} · Zone: ${state.selectedRallyZone}',
                                style: const TextStyle(
                                  color: Color(0xFFFFECD2),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 72,
                          height: 72,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: CustomPaint(
                            painter: _PassQrPainter(
                              '${child?.id ?? 'CH'}-${adult?.id ?? 'AD'}',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 12),
                    const Text(
                      'AUTHORIZED ADULT',
                      style: TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      adult != null
                          ? '${adult.name} (${adult.relationship})'
                          : 'Primary Guardian',
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'PICKUP CODE WORD',
                                  style: TextStyle(
                                    color: Color(0xFFFFD6BA),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _revealCode
                                      ? vault.codeWord
                                      : '•••••• ••••••',
                                  style: textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (_revealCode)
                                  Text(
                                    vault.phoneticHint,
                                    style: const TextStyle(
                                      color: Color(0xFFE0F7F4),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _revealCode = !_revealCode),
                            icon: Icon(
                              _revealCode
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Issued: $nowLabel',
                      style: const TextStyle(
                        color: Color(0xFFD8F3EE),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PassQrPainter extends CustomPainter {
  const _PassQrPainter(this.seed);

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1D3557);
    const grid = 6;
    final cell = size.width / grid;
    final hash = seed.codeUnits.fold<int>(19, (a, b) => a * 31 + b);
    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        final corner = (r < 2 && c < 2) ||
            (r < 2 && c >= grid - 2) ||
            (r >= grid - 2 && c < 2);
        final bit = ((hash >> ((r * grid + c) % 24)) & 1) == 1;
        if (corner || bit) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell - 1, cell - 1),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PassQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
