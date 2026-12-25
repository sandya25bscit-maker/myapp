import 'package:material_ui/material_ui.dart';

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
    ready: Color(0xFF1B7F4D),
    readyContainer: Color(0xFFD8F3E5),
    onReadyContainer: Color(0xFF0A3A22),
    warning: Color(0xFFB54708),
    warningContainer: Color(0xFFFEF0C7),
    onWarningContainer: Color(0xFF4E1D09),
  );

  static const PickupColors dark = PickupColors(
    urgent: Color(0xFFF97066),
    urgentContainer: Color(0xFF4C1613),
    onUrgentContainer: Color(0xFFFEE4E2),
    ready: Color(0xFF5AD492),
    readyContainer: Color(0xFF0F3D26),
    onReadyContainer: Color(0xFFD8F3E5),
    warning: Color(0xFFFDB022),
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

abstract final class AppTheme {
  static const Color seedColor = Color(0xFF0F6E6E);
  static const Color secondarySeed = Color(0xFF3B5B7C);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      secondary: secondarySeed,
      brightness: Brightness.light,
    );
    return _buildTheme(colorScheme, PickupColors.light);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      secondary: secondarySeed,
      brightness: Brightness.dark,
    );
    return _buildTheme(colorScheme, PickupColors.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    PickupColors pickupColors,
  ) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: [pickupColors],
      scaffoldBackgroundColor:
          isDark ? colorScheme.surface : const Color(0xFFF4F7F7),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor:
            isDark ? colorScheme.surface : const Color(0xFFF4F7F7),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLowest,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        indicatorColor: colorScheme.primaryContainer,
        backgroundColor: colorScheme.surfaceContainerLowest,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

extension PickupThemeContext on BuildContext {
  PickupColors get pickupColors =>
      Theme.of(this).extension<PickupColors>() ?? PickupColors.light;
}
