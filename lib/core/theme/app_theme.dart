import 'package:flutter/material.dart';

class AppColors {
  // Primary palette — deep teal/indigo (clinical feel)
  static const Color primary = Color(0xFF1A6B8A);
  static const Color primaryLight = Color(0xFF4A9AB5);
  static const Color primaryDark = Color(0xFF0D4D66);

  // Accent — warm amber (energy, gamification)
  static const Color accent = Color(0xFFFF8C00);
  static const Color accentLight = Color(0xFFFFB74D);

  // Success / Correct
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFF81C784);

  // Error / Wrong
  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFEF9A9A);

  // Warning
  static const Color warning = Color(0xFFF57F17);
  static const Color warningLight = Color(0xFFFFCC02);

  // Neutrals
  static const Color surface = Color(0xFFF6F8FB);
  static const Color surfaceDark = Color(0xFF131522);
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E2235);

  // Apple & Samsung Glassmorphism Tokens
  static const Color glassLight = Color(0xCCFFFFFF);
  static const Color glassDark = Color(0xCC1E2235);
  static const Color glassBorderLight = Color(0x331A6B8A);
  static const Color glassBorderDark = Color(0x22FFFFFF);

  // Optical cross colors
  static const Color sphereMeridian = Color(0xFF1A6B8A);
  static const Color cylinderMeridian = Color(0xFFE53935);
  static const Color axisLine = Color(0xFF43A047);

  // OptiBot chat
  static const Color optibotBubble = Color(0xFF1A6B8A);
  static const Color userBubble = Color(0xFF4A9AB5);

  // Gamification
  static const Color xpGold = Color(0xFFFFD700);
  static const Color streakFire = Color(0xFFFF6B35);
  static const Color levelBadge = Color(0xFF7B1FA2);
}

/// Global iOS & One UI bouncing physics
class IOSOneUIScrollBehavior extends MaterialScrollBehavior {
  const IOSOneUIScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

class AppTheme {
  static ThemeData createLightTheme(ColorScheme? dynamicColorScheme) {
    final colorScheme = dynamicColorScheme?.copyWith(brightness: Brightness.light) ??
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
          error: AppColors.error,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: 'Poppins',
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: dynamicColorScheme != null ? colorScheme.surfaceContainerLow : AppColors.cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.08)),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 54),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dynamicColorScheme != null ? colorScheme.surfaceContainerLowest : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        labelStyle: TextStyle(color: colorScheme.primary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.primary.withValues(alpha: 0.15),
        labelStyle: TextStyle(color: colorScheme.primary, fontFamily: 'Poppins'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static ThemeData createDarkTheme(ColorScheme? dynamicColorScheme) {
    final colorScheme = dynamicColorScheme?.copyWith(brightness: Brightness.dark) ??
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          primary: AppColors.primaryLight,
          secondary: AppColors.accentLight,
          surface: AppColors.surfaceDark,
          error: AppColors.errorLight,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: 'Poppins',
      appBarTheme: AppBarTheme(
        backgroundColor: dynamicColorScheme != null ? colorScheme.surfaceContainer : AppColors.primaryDark,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: dynamicColorScheme != null ? colorScheme.surfaceContainer : AppColors.cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.white12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 54),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dynamicColorScheme != null ? colorScheme.surfaceContainerHigh : AppColors.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        labelStyle: TextStyle(color: colorScheme.primary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.primary.withValues(alpha: 0.25),
        labelStyle: TextStyle(color: colorScheme.primary, fontFamily: 'Poppins'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static ThemeData get lightTheme => createLightTheme(null);
  static ThemeData get darkTheme => createDarkTheme(null);
}
