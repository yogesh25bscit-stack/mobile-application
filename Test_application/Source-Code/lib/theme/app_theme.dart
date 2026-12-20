import 'package:flutter/material.dart';

/// Consistent spacing constants used across all screens and widgets.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
}

/// Consistent corner radii used across cards, buttons, inputs, and pills.
class AppRadius {
  AppRadius._();

  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;
}

/// Modern legal-tech Material 3 theme (light & dark) for Legal Awareness.
class AppTheme {
  AppTheme._();

  // Core Legal-Tech Palette
  static const Color primaryNavy = Color(0xFF102A43);
  static const Color secondaryRoyalBlue = Color(0xFF2563EB);
  static const Color lightBackground = Color(0xFFF7F9FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF0F4F8);
  static const Color lightBorder = Color(0xFFD9E2EC);
  static const Color lightTextPrimary = Color(0xFF102A43);
  static const Color lightTextSecondary = Color(0xFF486581);

  static const Color darkBackground = Color(0xFF0B1522);
  static const Color darkSurface = Color(0xFF132235);
  static const Color darkSurfaceElevated = Color(0xFF1A2D45);
  static const Color darkBorder = Color(0xFF2A405B);
  static const Color darkTextPrimary = Color(0xFFF0F4F8);
  static const Color darkTextSecondary = Color(0xFFBCCCDC);

  // Semantic Status & Priority Colors
  static const Color softGreen = Color(0xFF16A34A);
  static const Color softAmber = Color(0xFFD97706);
  static const Color softRed = Color(0xFFDC2626);
  static const Color softOrange = Color(0xFFEA580C);

  static const Color darkSoftGreen = Color(0xFF4ADE80);
  static const Color darkSoftAmber = Color(0xFFFBBF24);
  static const Color darkSoftRed = Color(0xFFF87171);
  static const Color darkSoftOrange = Color(0xFFFB923C);
  static const Color darkRoyalBlue = Color(0xFF60A5FA);

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: primaryNavy,
      brightness: Brightness.light,
      primary: primaryNavy,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDCE7F3),
      onPrimaryContainer: primaryNavy,
      secondary: secondaryRoyalBlue,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDBEAFE),
      onSecondaryContainer: const Color(0xFF1E3A8A),
      surface: lightSurface,
      onSurface: lightTextPrimary,
      onSurfaceVariant: lightTextSecondary,
      surfaceContainerHighest: lightSurfaceMuted,
      outline: const Color(0xFF9FB3C8),
      outlineVariant: lightBorder,
      error: softRed,
    );
    return _buildTheme(scheme);
  }

  static ThemeData dark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: primaryNavy,
      brightness: Brightness.dark,
      primary: darkRoyalBlue,
      onPrimary: const Color(0xFF071324),
      primaryContainer: const Color(0xFF1E3A5F),
      onPrimaryContainer: const Color(0xFFDCE7F3),
      secondary: const Color(0xFF93C5FD),
      onSecondary: const Color(0xFF0A192F),
      secondaryContainer: const Color(0xFF1D3557),
      onSecondaryContainer: const Color(0xFFDBEAFE),
      surface: darkSurface,
      onSurface: darkTextPrimary,
      onSurfaceVariant: darkTextSecondary,
      surfaceContainerHighest: darkSurfaceElevated,
      outline: const Color(0xFF627D98),
      outlineVariant: darkBorder,
      error: darkSoftRed,
    );
    return _buildTheme(scheme);
  }

  static TextTheme _buildTextTheme(ColorScheme scheme) {
    return TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        height: 1.25,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.35,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.8,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.4,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  static ThemeData _buildTheme(ColorScheme scheme) {
    final bool isDark = scheme.brightness == Brightness.dark;
    final Color scaffoldBg = isDark ? darkBackground : lightBackground;
    final TextTheme textTheme = _buildTextTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? darkSurface : lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor:
            isDark ? scheme.primaryContainer : const Color(0xFFDBEAFE),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 2,
        height: 70,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
              size: 23,
            );
          },
        ),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            );
          },
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? darkSurface : lightSurface,
        selectedColor: isDark ? scheme.primaryContainer : scheme.primary,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? scheme.onPrimaryContainer : Colors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkSurface : lightSurface,
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.secondary, width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? scheme.primary : primaryNavy,
          foregroundColor: isDark ? scheme.onPrimary : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? scheme.primary : primaryNavy,
          side: BorderSide(color: scheme.outlineVariant, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? darkRoyalBlue : secondaryRoyalBlue,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? darkSurface : lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withAlpha(140),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? darkSurfaceElevated : primaryNavy,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }

  static Color statusComplete(Brightness brightness) =>
      brightness == Brightness.dark ? darkSoftGreen : softGreen;

  static Color statusPartial(Brightness brightness) =>
      brightness == Brightness.dark ? darkSoftAmber : softAmber;

  static Color statusMissing(Brightness brightness) =>
      brightness == Brightness.dark ? darkSoftRed : softRed;

  static Color priorityCritical(Brightness brightness) =>
      brightness == Brightness.dark ? darkSoftRed : softRed;

  static Color priorityHigh(Brightness brightness) =>
      brightness == Brightness.dark ? darkSoftOrange : softOrange;

  static Color priorityMedium(Brightness brightness) =>
      brightness == Brightness.dark ? darkRoyalBlue : secondaryRoyalBlue;
}
