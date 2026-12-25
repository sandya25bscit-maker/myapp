import 'package:material_ui/material_ui.dart';

import '../../models/pickup_plan_state.dart';
import '../../state/plan_scope.dart';

@immutable
class PickupColors extends ThemeExtension<PickupColors> {
  const PickupColors({
    required this.urgent,
    required this.urgentContainer,
    required this.onUrgentContainer,
    required this.ready,
    required this.readyContainer,
    required this.onReadyContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color urgent;
  final Color urgentContainer;
  final Color onUrgentContainer;
  final Color ready;
  final Color readyContainer;
  final Color onReadyContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;

  static const PickupColors light = PickupColors(
    urgent: Color(0xFFB42318),
    urgentContainer: Color(0xFFFEE4E2),
    onUrgentContainer: Color(0xFF55160C),
    ready: Color(0xFF2A9D8F),
    readyContainer: Color(0xFFD5F0EC),
    onReadyContainer: Color(0xFF0E3F39),
    warning: Color(0xFFC25E00),
    warningContainer: Color(0xFFFFE8D6),
    onWarningContainer: Color(0xFF4E2300),
  );

  static const PickupColors dark = PickupColors(
    urgent: Color(0xFFFF6B6B),
    urgentContainer: Color(0xFF4C1613),
    onUrgentContainer: Color(0xFFFEE4E2),
    ready: Color(0xFF34D399),
    readyContainer: Color(0xFF0F3D26),
    onReadyContainer: Color(0xFFD8F3E5),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF4A2506),
    onWarningContainer: Color(0xFFFEF0C7),
  );

  @override
  PickupColors copyWith({
    Color? urgent,
    Color? urgentContainer,
    Color? onUrgentContainer,
    Color? ready,
    Color? readyContainer,
    Color? onReadyContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return PickupColors(
      urgent: urgent ?? this.urgent,
      urgentContainer: urgentContainer ?? this.urgentContainer,
      onUrgentContainer: onUrgentContainer ?? this.onUrgentContainer,
      ready: ready ?? this.ready,
      readyContainer: readyContainer ?? this.readyContainer,
      onReadyContainer: onReadyContainer ?? this.onReadyContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  PickupColors lerp(ThemeExtension<PickupColors>? other, double t) {
    if (other is! PickupColors) return this;
    return PickupColors(
      urgent: Color.lerp(urgent, other.urgent, t)!,
      urgentContainer: Color.lerp(urgentContainer, other.urgentContainer, t)!,
      onUrgentContainer:
          Color.lerp(onUrgentContainer, other.onUrgentContainer, t)!,
      ready: Color.lerp(ready, other.ready, t)!,
      readyContainer: Color.lerp(readyContainer, other.readyContainer, t)!,
      onReadyContainer:
          Color.lerp(onReadyContainer, other.onReadyContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

class ThemePaletteSpec {
  const ThemePaletteSpec({
    required this.gradientStart,
    required this.gradientEnd,
    required this.accent,
    required this.textColor,
    required this.confirmColor,
    required this.cardColor,
    required this.waveColor,
    required this.isDarkSurface,
  });

  final Color gradientStart;
  final Color gradientEnd;
  final Color accent;
  final Color textColor;
  final Color confirmColor;
  final Color cardColor;
  final Color waveColor;
  final bool isDarkSurface;

  static ThemePaletteSpec resolve({
    required CalmingTheme calmingTheme,
    required SafetyMode safetyMode,
    required Brightness brightness,
    bool lowStimulus = false,
  }) {
    if (lowStimulus && safetyMode == SafetyMode.prepare) {
      return brightness == Brightness.dark
          ? const ThemePaletteSpec(
              gradientStart: Color(0xFF1E2226),
              gradientEnd: Color(0xFF252A2E),
              accent: Color(0xFF8AB4A8),
              textColor: Color(0xFFE8ECEF),
              confirmColor: Color(0xFF6BA89B),
              cardColor: Color(0xCC2A3035),
              waveColor: Color(0x148AB4A8),
              isDarkSurface: true,
            )
          : const ThemePaletteSpec(
              gradientStart: Color(0xFFF3F4F2),
              gradientEnd: Color(0xFFE6EAE6),
              accent: Color(0xFF5D7A72),
              textColor: Color(0xFF24302C),
              confirmColor: Color(0xFF4F7C71),
              cardColor: Color(0xE6FAFBFA),
              waveColor: Color(0x145D7A72),
              isDarkSurface: false,
            );
    }
    if (safetyMode == SafetyMode.incident) {
      return const ThemePaletteSpec(
        gradientStart: Color(0xFF132238),
        gradientEnd: Color(0xFF0F4C5C),
        accent: Color(0xFFFF6B6B),
        textColor: Color(0xFFF8FAFC),
        confirmColor: Color(0xFF2EC4B6),
        cardColor: Color(0xCC1B2B44),
        waveColor: Color(0x26FF6B6B),
        isDarkSurface: true,
      );
    }

    if (safetyMode == SafetyMode.allClear) {
      if (brightness == Brightness.dark) {
        return const ThemePaletteSpec(
          gradientStart: Color(0xFF0B2E24),
          gradientEnd: Color(0xFF134E3A),
          accent: Color(0xFF34D399),
          textColor: Color(0xFFECFDF5),
          confirmColor: Color(0xFF10B981),
          cardColor: Color(0xCC12382B),
          waveColor: Color(0x2434D399),
          isDarkSurface: true,
        );
      }
      return const ThemePaletteSpec(
        gradientStart: Color(0xFFD8F8EA),
        gradientEnd: Color(0xFFA7F3D0),
        accent: Color(0xFF059669),
        textColor: Color(0xFF064E3B),
        confirmColor: Color(0xFF059669),
        cardColor: Color(0xDDF4FFF9),
        waveColor: Color(0x33059669),
        isDarkSurface: false,
      );
    }

    if (calmingTheme == CalmingTheme.twilightSafe ||
        brightness == Brightness.dark) {
      if (calmingTheme == CalmingTheme.twilightSafe) {
        return const ThemePaletteSpec(
          gradientStart: Color(0xFF1E1B4B),
          gradientEnd: Color(0xFF312E81),
          accent: Color(0xFFFBBF24),
          textColor: Color(0xFFF8FAFC),
          confirmColor: Color(0xFF34D399),
          cardColor: Color(0xCC25225C),
          waveColor: Color(0x26FBBF24),
          isDarkSurface: true,
        );
      }
      return const ThemePaletteSpec(
        gradientStart: Color(0xFF1B1624),
        gradientEnd: Color(0xFF2B212E),
        accent: Color(0xFFF4A261),
        textColor: Color(0xFFF8F2EC),
        confirmColor: Color(0xFF34D399),
        cardColor: Color(0xCC241E2C),
        waveColor: Color(0x22F4A261),
        isDarkSurface: true,
      );
    }

    return switch (calmingTheme) {
      CalmingTheme.seaGlassCalm => const ThemePaletteSpec(
          gradientStart: Color(0xFFE0F7F4),
          gradientEnd: Color(0xFF80CBC4),
          accent: Color(0xFF00796B),
          textColor: Color(0xFF0E3B3E),
          confirmColor: Color(0xFF00796B),
          cardColor: Color(0xDCF4FFFD),
          waveColor: Color(0x2B00796B),
          isDarkSurface: false,
        ),
      CalmingTheme.goldenSage => const ThemePaletteSpec(
          gradientStart: Color(0xFFF1F5EC),
          gradientEnd: Color(0xFFB7C9A8),
          accent: Color(0xFFC85A32),
          textColor: Color(0xFF1F2D24),
          confirmColor: Color(0xFF2A9D8F),
          cardColor: Color(0xDCFAFDF7),
          waveColor: Color(0x26C85A32),
          isDarkSurface: false,
        ),
      CalmingTheme.sunrisePeach || CalmingTheme.twilightSafe =>
        const ThemePaletteSpec(
          gradientStart: Color(0xFFFFECD2),
          gradientEnd: Color(0xFFFCB69F),
          accent: Color(0xFFF4A261),
          textColor: Color(0xFF1D3557),
          confirmColor: Color(0xFF2A9D8F),
          cardColor: Color(0xDCFFF9F4),
          waveColor: Color(0x2BF4A261),
          isDarkSurface: false,
        ),
    };
  }
}

abstract final class AppTheme {
  static const Color horizonStart = Color(0xFFFFF1E6);
  static const Color horizonEnd = Color(0xFFFFD6BA);
  static const Color horizonAccent = Color(0xFFF4A261);
  static const Color horizonText = Color(0xFF1D3557);
  static const Color horizonConfirm = Color(0xFF2A9D8F);
  static const Color warmCreamGlass = Color(0xDCFFF9F4);

  static ThemeData light({
    CalmingTheme calmingTheme = CalmingTheme.sunrisePeach,
    SafetyMode safetyMode = SafetyMode.prepare,
    bool lowStimulus = false,
  }) {
    final spec = ThemePaletteSpec.resolve(
      calmingTheme: calmingTheme,
      safetyMode: safetyMode,
      brightness: Brightness.light,
      lowStimulus: lowStimulus,
    );
    return _buildFromSpec(spec);
  }

  static ThemeData dark({
    CalmingTheme calmingTheme = CalmingTheme.sunrisePeach,
    SafetyMode safetyMode = SafetyMode.prepare,
    bool lowStimulus = false,
  }) {
    final spec = ThemePaletteSpec.resolve(
      calmingTheme: calmingTheme,
      safetyMode: safetyMode,
      brightness: Brightness.dark,
      lowStimulus: lowStimulus,
    );
    return _buildFromSpec(spec);
  }

  static ThemeData _buildFromSpec(ThemePaletteSpec spec) {
    final brightness =
        spec.isDarkSurface ? Brightness.dark : Brightness.light;
    final base = ColorScheme.fromSeed(
      seedColor: spec.confirmColor,
      secondary: spec.accent,
      brightness: brightness,
    );
    final colorScheme = base.copyWith(
      primary: spec.isDarkSurface ? spec.accent : spec.textColor,
      onPrimary: spec.isDarkSurface ? const Color(0xFF111827) : Colors.white,
      secondary: spec.confirmColor,
      tertiary: spec.accent,
      surface: spec.gradientStart,
      onSurface: spec.textColor,
      onSurfaceVariant: spec.isDarkSurface
          ? spec.textColor.withValues(alpha: 0.78)
          : spec.textColor.withValues(alpha: 0.76),
      surfaceContainerLowest: spec.cardColor,
    );

    final pickupColors =
        spec.isDarkSurface ? PickupColors.dark : PickupColors.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: [pickupColors],
      scaffoldBackgroundColor: spec.gradientStart,
      textTheme: Typography.material2021().englishLike.apply(
            bodyColor: spec.textColor,
            displayColor: spec.textColor,
          ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: spec.textColor,
      ),
      cardTheme: CardThemeData(
        elevation: 3,
        shadowColor: Colors.black.withValues(
          alpha: spec.isDarkSurface ? 0.35 : 0.09,
        ),
        color: spec.cardColor,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: spec.isDarkSurface
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        indicatorColor: spec.accent.withValues(
          alpha: spec.isDarkSurface ? 0.28 : 0.30,
        ),
        backgroundColor: spec.cardColor.withValues(alpha: 0.92),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: spec.isDarkSurface
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.78),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

/// Mode-shifting animated gradient background with layered organic waves & blobs.
class WarmHorizonSurface extends StatelessWidget {
  const WarmHorizonSurface({
    super.key,
    required this.child,
    this.overrideTheme,
    this.overrideMode,
  });

  final Widget child;
  final CalmingTheme? overrideTheme;
  final SafetyMode? overrideMode;

  @override
  Widget build(BuildContext context) {
    final plan = PlanScope.maybeOf(context);
    final calmingTheme =
        overrideTheme ?? plan?.calmingTheme ?? CalmingTheme.sunrisePeach;
    final safetyMode =
        overrideMode ?? plan?.safetyMode ?? SafetyMode.prepare;
    final lowStimulus = plan?.state.lowStimulusMode ?? false;
    final reducedMotion = plan?.state.reducedMotion ?? false;
    final brightness = Theme.of(context).brightness;
    final spec = ThemePaletteSpec.resolve(
      calmingTheme: calmingTheme,
      safetyMode: safetyMode,
      brightness: brightness,
      lowStimulus: lowStimulus,
    );

    return AnimatedContainer(
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [spec.gradientStart, spec.gradientEnd],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _OrganicBackdropPainter(
                  waveColor: spec.waveColor,
                  accentColor: spec.accent.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _OrganicBackdropPainter extends CustomPainter {
  const _OrganicBackdropPainter({
    required this.waveColor,
    required this.accentColor,
  });

  final Color waveColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft top-right organic blob
    final blobPaint = Paint()..color = accentColor;
    canvas.drawCircle(Offset(w * 0.88, h * 0.12), w * 0.34, blobPaint);

    // Soft mid-left organic blob
    canvas.drawCircle(Offset(w * 0.08, h * 0.56), w * 0.28, blobPaint);

    // Layered bottom organic wave
    final wavePath = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.32, h * 0.72, w * 0.64, h * 0.82)
      ..quadraticBezierTo(w * 0.86, h * 0.89, w, h * 0.79)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wavePath, Paint()..color = waveColor);
  }

  @override
  bool shouldRepaint(covariant _OrganicBackdropPainter oldDelegate) =>
      oldDelegate.waveColor != waveColor ||
      oldDelegate.accentColor != accentColor;
}

extension PickupThemeContext on BuildContext {
  PickupColors get pickupColors =>
      Theme.of(this).extension<PickupColors>() ?? PickupColors.light;
}
