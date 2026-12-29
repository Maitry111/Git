import 'package:material_ui/material_ui.dart';

class AppColors {
  // Surfaces & Backgrounds
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFCBD5E1);

  // Brand & Accents
  static const Color primary = Color(0xFF047857);
  static const Color primaryDark = Color(0xFF065F46);
  static const Color primaryTint = Color(0xFFD1FAE5);
  static const Color onPrimaryTint = Color(0xFF064E3B);

  static const Color secondary = Color(0xFF1E293B);
  static const Color accent = Color(0xFFB45309);
  static const Color accentTint = Color(0xFFFEF3C7);
  static const Color onAccentTint = Color(0xFF78350F);

  // Text & Icons
  static const Color textMain = Color(0xFF0F172A);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textMuted = Color(0xFF475569);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Semantic Financial States
  static const Color income = Color(0xFF15803D);
  static const Color incomeBg = Color(0xFFDCFCE7);
  static const Color expense = Color(0xFFBE123C);
  static const Color expenseBg = Color(0xFFFFE4E6);

  // Card Gradient Colors (List<Color> for LinearGradient(colors: ...))
  static const List<Color> cardGradient = [
    Color(0xFF065F46),
    Color(0xFF047857),
  ];

  // Category & Chart Palette
  static const List<Color> categoryPalette = [
    Color(0xFF047857),
    Color(0xFF1D4ED8),
    Color(0xFFB45309),
    Color(0xFFBE123C),
    Color(0xFF6D28D9),
    Color(0xFF0F766E),
  ];
}