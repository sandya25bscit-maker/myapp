import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Mode-aware animated backdrop with organic waves and responsive framing.
class WarmHorizonBackdrop extends StatelessWidget {
  const WarmHorizonBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WarmHorizonSurface(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded glassmorphic surface card for auth and onboarding views.
class GlassAuthCard extends StatelessWidget {
  const GlassAuthCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark
        ? const Color(0xB8182026)
        : const Color(0xCCFDFCF9);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.78);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.08),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// PickupSafe shield + child-safety brand emblem.
class PickupSafeLogo extends StatelessWidget {
  const PickupSafeLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F6E6E),
            Color(0xFF1A8A7D),
            Color(0xFFE07A5F),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F6E6E).withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shield_rounded,
            size: size * 0.62,
            color: Colors.white.withValues(alpha: 0.94),
          ),
          Positioned(
            bottom: size * 0.23,
            child: Icon(
              Icons.family_restroom_rounded,
              size: size * 0.30,
              color: const Color(0xFF0F6E6E),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom-painted warm horizon child-safety illustration.
class ChildSafetyIllustration extends StatelessWidget {
  const ChildSafetyIllustration({super.key, this.height = 148});

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ChildSafetyPainter(isDark: isDark),
      ),
    );
  }
}

class _ChildSafetyPainter extends CustomPainter {
  const _ChildSafetyPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;

    // Warm horizon sun glow
    final sunCenter = Offset(centerX, h * 0.62);
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFB76B).withValues(alpha: isDark ? 0.55 : 0.85),
          const Color(0xFFE07A5F).withValues(alpha: isDark ? 0.22 : 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: h * 0.58));
    canvas.drawCircle(sunCenter, h * 0.58, sunPaint);

    // Horizon ground hill
    final hillPath = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(centerX, h * 0.58, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final hillPaint = Paint()
      ..color = isDark
          ? const Color(0xFF153838).withValues(alpha: 0.85)
          : const Color(0xFF0F6E6E).withValues(alpha: 0.14);
    canvas.drawPath(hillPath, hillPaint);

    // Protective shield arc behind figures
    final arcPaint = Paint()
      ..color = isDark
          ? const Color(0xFF5AD492).withValues(alpha: 0.45)
          : const Color(0xFF0F6E6E).withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX, h * 0.62),
        width: h * 0.92,
        height: h * 0.82,
      ),
      3.4,
      2.62,
      false,
      arcPaint,
    );

    final figureColor =
        isDark ? const Color(0xFFE6F4F1) : const Color(0xFF0D4E4E);
    final childColor =
        isDark ? const Color(0xFFFFB76B) : const Color(0xFFD9644A);

    final adultPaint = Paint()..color = figureColor;
    final childPaint = Paint()..color = childColor;

    // Guardian figure (left)
    final adultX = centerX - 18;
    canvas.drawCircle(Offset(adultX, h * 0.36), 9.5, adultPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(adultX, h * 0.58),
          width: 18,
          height: 28,
        ),
        const Radius.circular(9),
      ),
      adultPaint,
    );

    // Child figure (right)
    final childX = centerX + 16;
    canvas.drawCircle(Offset(childX, h * 0.48), 7.5, childPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(childX, h * 0.64),
          width: 14,
          height: 20,
        ),
        const Radius.circular(7),
      ),
      childPaint,
    );

    // Joined hands link
    final linkPaint = Paint()
      ..color = figureColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(adultX + 7, h * 0.56),
      Offset(childX - 6, h * 0.60),
      linkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ChildSafetyPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
