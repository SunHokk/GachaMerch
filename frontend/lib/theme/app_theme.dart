import 'package:flutter/material.dart';

class AppTheme {
  // ── Brand Colors (Honkai Star Rail palette) ────────────────────────────────
  static const Color primaryDark    = Color(0xFF0A0E1A); // Deep space black
  static const Color primaryMid     = Color(0xFF111827); // Dark navy
  static const Color primaryLight   = Color(0xFF1E2A3A); // Steel navy
  static const Color accentGold     = Color(0xFFD4AF37); // Stellar gold
  static const Color accentGoldLight= Color(0xFFF5D76E); // Light gold shimmer
  static const Color accentBlue     = Color(0xFF4FC3F7); // Astral blue
  static const Color accentPurple   = Color(0xFF9C6FE4); // Void purple
  static const Color accentRed      = Color(0xFFE53935); // Danger red
  static const Color star3Color     = Color(0xFF78909C); // 3-star silver
  static const Color star4Color     = Color(0xFF9C6FE4); // 4-star purple
  static const Color star5Color     = Color(0xFFFFB300); // 5-star gold
  static const Color surfaceCard    = Color(0xFF162032); // Card background
  static const Color surfaceDivider = Color(0xFF2A3A4A); // Divider lines
  static const Color textPrimary    = Color(0xFFE8ECF0); // Primary text
  static const Color textSecondary  = Color(0xFF8FA3B8); // Secondary text
  static const Color textGold       = Color(0xFFD4AF37); // Gold text
  static const Color successGreen   = Color(0xFF43A047); // Success states
  static const Color errorRed       = Color(0xFFE53935); // Error states

  // ── Text Styles ────────────────────────────────────────────────────────────
  static const TextStyle displayTitle = TextStyle(
    fontFamily: 'Cinzel',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: accentGold,
    letterSpacing: 2.0,
  );

  static const TextStyle pageTitle = TextStyle(
    fontFamily: 'Cinzel',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 1.5,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: accentGold,
    letterSpacing: 1.2,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.5,
  );

  static const TextStyle bodyText = TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.3,
  );

  static const TextStyle priceText = TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: accentGold,
    letterSpacing: 0.5,
  );

  static const TextStyle buttonText = TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: primaryDark,
    letterSpacing: 1.5,
  );

  static const TextStyle captionText = TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.3,
  );

  // ── ThemeData ──────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      primaryColor: accentGold,
      colorScheme: const ColorScheme.dark(
        primary:   accentGold,
        secondary: accentBlue,
        surface:   surfaceCard,
        error:     errorRed,
      ),
      fontFamily: 'Rajdhani',
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryMid,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: pageTitle,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentGold,
          foregroundColor: primaryDark,
          textStyle: buttonText,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 4,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentGold,
          side: const BorderSide(color: accentGold, width: 1.5),
          textStyle: buttonText.copyWith(color: accentGold),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: primaryLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: surfaceDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: surfaceDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: accentGold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorRed),
        ),
        labelStyle: bodyText,
        hintStyle: bodyText.copyWith(color: textSecondary.withOpacity(0.5)),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: surfaceDivider, width: 0.5),
        ),
      ),
      dividerColor: surfaceDivider,
      iconTheme: const IconThemeData(color: textSecondary),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: primaryMid,
        selectedItemColor: accentGold,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceCard,
        contentTextStyle: bodyText.copyWith(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaryLight,
        selectedColor: accentGold.withOpacity(0.2),
        labelStyle: bodyText,
        side: const BorderSide(color: surfaceDivider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: primaryMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: pageTitle,
        contentTextStyle: bodyText,
      ),
    );
  }

  // ── Star rating color helper ───────────────────────────────────────────────
  static Color starColor(int rating) {
    switch (rating) {
      case 5: return star5Color;
      case 4: return star4Color;
      default: return star3Color;
    }
  }

  // ── Gradient helpers ───────────────────────────────────────────────────────
  static LinearGradient get goldGradient => LinearGradient(
    colors: [accentGold, accentGoldLight, accentGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get cardGradient => LinearGradient(
    colors: [surfaceCard, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get backgroundGradient => LinearGradient(
    colors: [primaryDark, primaryMid],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient starGradient(int rating) => LinearGradient(
    colors: [starColor(rating), starColor(rating).withOpacity(0.6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}