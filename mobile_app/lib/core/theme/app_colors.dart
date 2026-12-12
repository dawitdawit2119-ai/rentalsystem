import 'package:flutter/material.dart';

/// Semantic color palette customized for Ethiopian Rental Trust Platform.
/// Blends Ethiopian sovereign hues (deep emerald, warm gold, crimson)
/// with modern fintech and government credential tones.
class AppColors {
  AppColors._();

  // Primary Brand - Ethiopian Deep Emerald
  static const Color primary = Color(0xFF0F5B38);
  static const Color primaryLight = Color(0xFF16804F);
  static const Color primaryDark = Color(0xFF093B24);
  static const Color primaryContainer = Color(0xFFE2F5EB);

  // Secondary Sovereign Gold
  static const Color gold = Color(0xFFD97706);
  static const Color goldLight = Color(0xFFFDE68A);
  static const Color goldDark = Color(0xFF92400E);
  static const Color goldContainer = Color(0xFFFEF3C7);

  // Government & Fayda National ID Blue
  static const Color faydaNavy = Color(0xFF0B192C);
  static const Color faydaBlue = Color(0xFF1E3E62);
  static const Color faydaAccent = Color(0xFF00ADB5);

  // Payment Provider Accents
  static const Color telebirr = Color(0xFF007DC5);
  static const Color chapa = Color(0xFF00B67A);
  static const Color cbeBirr = Color(0xFF7F226D);

  // Status & Proclamation Indicators
  static const Color statusDraft = Color(0xFF6B7280);
  static const Color statusAwaiting = Color(0xFFD97706);
  static const Color statusEscrowFunded = Color(0xFF2563EB);
  static const Color statusRegistered = Color(0xFF059669);
  static const Color statusOverdue = Color(0xFFDC2626);
  static const Color statusWarning = Color(0xFFEA580C);

  // Backgrounds & Neutrals
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color cardShadow = Color(0x0C000000);

  // Text & Borders
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderFocus = Color(0xFF0F5B38);
  static const Color divider = Color(0xFFEDF2F7);

  // Feedback
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
}
