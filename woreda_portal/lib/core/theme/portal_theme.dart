import 'package:flutter/material.dart';

/// Professional Ethiopian Civic Government Theme
/// Designed for Municipal Administration Portals enforcing Proclamation No. 1320/2024
class PortalTheme {
  PortalTheme._();

  // Civic Palette - Ethiopian Government Forest Green & National Gold
  static const Color primaryGreen = Color(0xFF0A4D2E);
  static const Color primaryGreenLight = Color(0xFF146A42);
  static const Color primaryGreenDark = Color(0xFF06331E);
  static const Color primaryGreenSurface = Color(0xFFEBF7F0);

  static const Color nationalGold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF7E7A9);
  static const Color goldDark = Color(0xFF9E7B15);
  static const Color goldContainer = Color(0xFFFFFBEB);

  // Administrative Canvas
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFFCBD5E1);

  // High-contrast Typography
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Statutory Status Colors
  static const Color statusCompliant = Color(0xFF15803D);
  static const Color statusCompliantBg = Color(0xFFDCFCE7);

  static const Color statusNearBreach = Color(0xFFB45309);
  static const Color statusNearBreachBg = Color(0xFFFEF3C7);

  static const Color statusBreached = Color(0xFFB91C1C);
  static const Color statusBreachedBg = Color(0xFFFEE2E2);

  static const Color statusPending = Color(0xFF1D4ED8);
  static const Color statusPendingBg = Color(0xFFDBEAFE);

  static const Color statusDisputed = Color(0xFF6D28D9);
  static const Color statusDisputedBg = Color(0xFFEDE9FE);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryGreen,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryGreen,
        onPrimary: textOnPrimary,
        primaryContainer: primaryGreenSurface,
        onPrimaryContainer: primaryGreenDark,
        secondary: nationalGold,
        onSecondary: textPrimary,
        secondaryContainer: goldContainer,
        onSecondaryContainer: goldDark,
        surface: surface,
        onSurface: textPrimary,
        error: statusBreached,
        onError: Colors.white,
      ),
      fontFamily: 'Segoe UI',
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: borderLight, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: statusBreached),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: statusBreached, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(color: primaryGreen, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(surfaceSecondary),
        headingTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
        dataRowColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.hovered)) {
            return const Color(0xFFF1F5F9);
          }
          return surface;
        }),
        dataTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 13.5,
        ),
        dividerThickness: 1,
        horizontalMargin: 20,
        columnSpacing: 24,
      ),
      dividerTheme: const DividerThemeData(
        color: borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
