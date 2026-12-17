import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'theme_model.dart';

/// Centralized typography & Material 3 theme using bundled offline font assets:
/// - `DMSerifDisplay` for display & headline titles
/// - `Lora` for scripture & devotional reading text (>= 17sp, 1.6 line height)
/// - `InstrumentSans` for UI labels, controls, and body copy
///
/// Type scale (no size below 12):
/// display 32 · headline 24 · title 20 · titleSmall/reading 17 ·
/// body 16 · bodySmall 14 · label 13 · caption 12
class AppTheme {
  static const String displayFont = 'DMSerifDisplay';
  static const String readingFont = 'Lora';
  static const String uiFont = 'InstrumentSans';

  static ThemeData getTheme(AppThemeOption themeOption) {
    final textTheme = TextTheme(
      displayLarge: const TextStyle(
        fontFamily: displayFont,
        fontSize: 32,
        height: 1.18,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
      displayMedium: const TextStyle(
        fontFamily: displayFont,
        fontSize: 24,
        height: 1.22,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        letterSpacing: -0.2,
      ),
      headlineMedium: const TextStyle(
        fontFamily: displayFont,
        fontSize: 24,
        height: 1.22,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        letterSpacing: -0.2,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFont,
        fontSize: 20,
        height: 1.28,
        fontWeight: FontWeight.w400,
        color: themeOption.primaryAccent,
      ),
      titleMedium: const TextStyle(
        fontFamily: uiFont,
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      // Devotional reading & scripture serif style (17sp, 1.6 line height)
      titleSmall: const TextStyle(
        fontFamily: readingFont,
        fontSize: 17,
        height: 1.6,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      ),
      bodyLarge: const TextStyle(
        fontFamily: uiFont,
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      ),
      bodyMedium: const TextStyle(
        fontFamily: uiFont,
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
      bodySmall: const TextStyle(
        fontFamily: uiFont,
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: AppColors.textTertiary,
      ),
      labelLarge: const TextStyle(
        fontFamily: uiFont,
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.textPrimary,
      ),
      labelMedium: const TextStyle(
        fontFamily: uiFont,
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.textSecondary,
      ),
      labelSmall: const TextStyle(
        fontFamily: uiFont,
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: AppColors.textTertiary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: themeOption.gradient.first,
      fontFamily: uiFont,
      colorScheme: ColorScheme.dark(
        primary: themeOption.primaryAccent,
        secondary: AppColors.goldLight,
        surface: themeOption.cardBackground,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: themeOption.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.borderGold, width: 0.8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.black.withAlpha(80),
        hintStyle: const TextStyle(
          fontFamily: uiFont,
          color: AppColors.textTertiary,
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          fontFamily: uiFont,
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderGold, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: themeOption.primaryAccent, width: 1.4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: themeOption.primaryAccent,
        inactiveTrackColor: Colors.white24,
        thumbColor: themeOption.primaryAccent,
        trackHeight: 3,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }
}
