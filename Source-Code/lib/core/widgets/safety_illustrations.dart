import 'package:material_ui/material_ui.dart';

/// Abstract neighborhood map with glowing route path to a safe rally zone.
class NeighborhoodMapIllustration extends StatelessWidget {
  const NeighborhoodMapIllustration({super.key, this.height = 110});

  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _NeighborhoodMapPainter(
          primary: scheme.primary,
          accent: scheme.tertiary,
          confirm: scheme.secondary,
        ),
      ),
    );
  }
}

class _NeighborhoodMapPainter extends CustomPainter {
  const _NeighborhoodMapPainter({
    required this.primary,
    required this.accent,
    required this.confirm,
  });

  final Color primary;
  final Color accent;
  final Color confirm;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final blockPaint = Paint()..color = primary.withValues(alpha: 0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.16, w * 0.22, h * 0.30),
        const Radius.circular(10),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.50, w * 0.24, h * 0.34),
        const Radius.circular(10),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.70, h * 0.14, w * 0.20, h * 0.28),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    // Glowing route path
    final route = Path()
      ..moveTo(w * 0.16, h * 0.74)
      ..cubicTo(w * 0.34, h * 0.24, w * 0.56, h * 0.78, w * 0.82, h * 0.34);

    canvas.drawPath(
      route,
      Paint()
        ..color = accent.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      route,
      Paint()
        ..color = confirm
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    // Start & rally zone markers
    canvas.drawCircle(
      Offset(w * 0.16, h * 0.74),
      7,
      Paint()..color = accent,
    );
    canvas.drawCircle(
      Offset(w * 0.82, h * 0.34),
      11,
      Paint()..color = confirm.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      Offset(w * 0.82, h * 0.34),
      6.5,
      Paint()..color = confirm,
    );
  }

  @override
  bool shouldRepaint(covariant _NeighborhoodMapPainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.confirm != confirm;
}

/// Friendly safety lantern + shield badge.
class SafetyLanternBadge extends StatelessWidget {
  const SafetyLanternBadge({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.tertiary.withValues(alpha: 0.26),
            scheme.secondary.withValues(alpha: 0.22),
          ],
        ),
      ),
      child: Icon(
        Icons.light_mode_rounded,
        size: size * 0.52,
        color: scheme.primary,
      ),
    );
  }
}

/// Reassuring umbrella + shield illustration for offline backup kits.
class UmbrellaShieldBadge extends StatelessWidget {
  const UmbrellaShieldBadge({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.secondary.withValues(alpha: 0.22),
            scheme.tertiary.withValues(alpha: 0.26),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.beach_access_rounded,
            size: size * 0.56,
            color: scheme.secondary,
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: Icon(
              Icons.verified_user_rounded,
              size: size * 0.28,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
