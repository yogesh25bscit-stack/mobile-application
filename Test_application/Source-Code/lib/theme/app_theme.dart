import 'package:flutter/material.dart';

/// Material 3 theme configuration and semantic colors for Legal Awareness.
class AppTheme {
  AppTheme._();

  static const Color seedColor = Color(0xFF0F4C5C);
  static const Color accentAmber = Color(0xFFD97706);
  static const Color criticalRed = Color(0xFFDC2626);
  static const Color highOrange = Color(0xFFEA580C);
  static const Color mediumBlue = Color(0xFF2563EB);
  static const Color completeGreen = Color(0xFF15803D);

  static const Color darkCriticalRed = Color(0xFFF87171);
  static const Color darkHighOrange = Color(0xFFFB923C);
  static const Color darkMediumBlue = Color(0xFF60A5FA);
  static const Color darkCompleteGreen = Color(0xFF4ADE80);
  static const Color darkAmber = Color(0xFFFBBF24);

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return _buildTheme(scheme);
  }

  static ThemeData dark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(scheme);
  }

  static ThemeData _buildTheme(ColorScheme scheme) {
    final bool isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? scheme.surface : const Color(0xFFF6F8FA),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: isDark ? scheme.surface : const Color(0xFFF6F8FA),
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? scheme.surfaceContainer : Colors.white,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? scheme.surfaceContainerHigh : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static Color statusComplete(Brightness brightness) =>
      brightness == Brightness.dark ? darkCompleteGreen : completeGreen;

  static Color statusPartial(Brightness brightness) =>
      brightness == Brightness.dark ? darkAmber : accentAmber;

  static Color statusMissing(Brightness brightness) =>
      brightness == Brightness.dark ? darkCriticalRed : criticalRed;

  static Color priorityCritical(Brightness brightness) =>
      brightness == Brightness.dark ? darkCriticalRed : criticalRed;

  static Color priorityHigh(Brightness brightness) =>
      brightness == Brightness.dark ? darkHighOrange : highOrange;

  static Color priorityMedium(Brightness brightness) =>
      brightness == Brightness.dark ? darkMediumBlue : mediumBlue;
}
