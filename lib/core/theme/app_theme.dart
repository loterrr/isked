import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'app_shadows.dart';

/// Complete Playful Neo-Brutalist ThemeData Configuration.
class AppTheme {
  AppTheme._();

  // ── Light / Warm Cream Theme ──────────────────────────────

  static ThemeData get light {
    final textTheme = AppTypography.buildTextTheme(
      textColor: AppColors.text,
      mutedColor: AppColors.textMuted,
    );

    return ThemeData(
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
      ),
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.warmCream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.coralOrange,
        onPrimary: Colors.white,
        secondary: AppColors.brightYellow,
        onSecondary: AppColors.text,
        tertiary: AppColors.tealMint,
        onTertiary: AppColors.text,
        surface: AppColors.creamSurface,
        onSurface: AppColors.text,
        surfaceContainerHighest: AppColors.warmCream,
        onSurfaceVariant: AppColors.textMuted,
        error: AppColors.mutedRed,
        onError: Colors.white,
        outline: AppColors.darkOutline,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: AppColors.creamSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppShadows.borderLg,
          side: const BorderSide(color: AppColors.darkOutline, width: 2.0),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmCream,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.text, size: 24),
        actionsIconTheme: const IconThemeData(color: AppColors.text, size: 24),
        titleTextStyle: AppTypography.screenTitle(color: AppColors.text),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.creamSurface,
        selectedItemColor: AppColors.coralOrange,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showUnselectedLabels: true,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkOutline,
        thickness: 2,
        space: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.creamSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppShadows.borderMd,
          borderSide: const BorderSide(color: AppColors.darkOutline, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppShadows.borderMd,
          borderSide: const BorderSide(color: AppColors.darkOutline, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppShadows.borderMd,
          borderSide: const BorderSide(
            color: AppColors.coralOrange,
            width: 2.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppShadows.borderMd,
          borderSide: const BorderSide(color: AppColors.mutedRed, width: 2),
        ),
        hintStyle: AppTypography.bodyMedium(color: AppColors.textMuted),
        labelStyle: AppTypography.inputLabel(color: AppColors.text),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.creamSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppShadows.borderLg,
          side: const BorderSide(color: AppColors.darkOutline, width: 2.5),
        ),
        titleTextStyle: AppTypography.screenTitle(color: AppColors.text),
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.text),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.creamSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppShadows.radiusLg),
          ),
          side: BorderSide(color: AppColors.darkOutline, width: 2.5),
        ),
      ),
    );
  }

  // ── Dark Navy Theme ───────────────────────────────────────

  static ThemeData get dark {
    final textTheme = AppTypography.buildTextTheme(
      textColor: AppColors.textLight,
      mutedColor: AppColors.textLightMuted,
    );

    return ThemeData(
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
      ),
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.deepNavy,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.coralOrange,
        onPrimary: Colors.white,
        secondary: AppColors.brightYellow,
        onSecondary: AppColors.deepNavy,
        tertiary: AppColors.tealMint,
        onTertiary: AppColors.deepNavy,
        surface: AppColors.deepNavySurface,
        onSurface: AppColors.textLight,
        surfaceContainerHighest: AppColors.deepNavy,
        onSurfaceVariant: AppColors.textLightMuted,
        error: AppColors.mutedRed,
        onError: Colors.white,
        outline: AppColors.darkOutlineSoft,
      ),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: AppColors.deepNavySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppShadows.borderLg,
          side: const BorderSide(color: AppColors.warmCream, width: 2.0),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.deepNavy,
        foregroundColor: AppColors.textLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textLight, size: 24),
        actionsIconTheme: const IconThemeData(
          color: AppColors.textLight,
          size: 24,
        ),
        titleTextStyle: AppTypography.screenTitle(color: AppColors.textLight),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.deepNavySurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppShadows.borderLg,
          side: const BorderSide(color: AppColors.warmCream, width: 2.5),
        ),
        titleTextStyle: AppTypography.screenTitle(color: AppColors.textLight),
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textLight),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.deepNavySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppShadows.radiusLg),
          ),
          side: BorderSide(color: AppColors.warmCream, width: 2.5),
        ),
      ),
    );
  }
}
