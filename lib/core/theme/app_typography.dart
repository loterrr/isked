import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography System for Playful Neo-Brutalist Design System.
/// Uses [GoogleFonts.fredoka] for heavy, chunky display headings and uppercase labels.
/// Uses [GoogleFonts.plusJakartaSans] for crisp supporting body text and UI labels.
class AppTypography {
  AppTypography._();

  /// Shared title for secondary screens and editing sheets.
  static TextStyle screenTitle({Color color = AppColors.text}) =>
      GoogleFonts.fredoka(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
      );

  /// Shared heading style for the five main tabs.
  static TextStyle tabTitle({Color color = AppColors.text}) =>
      GoogleFonts.fredoka(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
      );

  // ── DISPLAY HEADINGS (Fredoka) ───────────────────────────

  /// Hero Display Title (36px, Heavy)
  static TextStyle displayHero({Color color = AppColors.textDark}) =>
      GoogleFonts.fredoka(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.1,
        letterSpacing: -0.5,
      );

  /// H1 Large Heading (28px, Bold)
  static TextStyle h1({Color color = AppColors.textDark}) =>
      GoogleFonts.fredoka(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.15,
      );

  /// H2 Section Title (22px, Bold)
  static TextStyle h2({Color color = AppColors.textDark}) =>
      GoogleFonts.fredoka(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.2,
      );

  /// H3 Card Title (18px, Medium-Bold)
  static TextStyle h3({Color color = AppColors.textDark}) =>
      GoogleFonts.fredoka(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.25,
      );

  /// Chunky Uppercase Badge Label (12px, Heavy Uppercase)
  static TextStyle uppercaseBadge({Color color = AppColors.textDark}) =>
      GoogleFonts.fredoka(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
        letterSpacing: 0.8,
      );

  // ── BODY & UI TEXT (Plus Jakarta Sans) ─────────────────────

  /// Body Large (16px, Regular)
  static TextStyle bodyLarge({Color color = AppColors.textDark}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.5,
      );

  /// Body Medium (14px, Medium)
  static TextStyle bodyMedium({Color color = AppColors.textDark}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.45,
      );

  /// Body Small / Muted (12px, Regular)
  static TextStyle bodySmall({Color color = AppColors.textMuted}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.4,
      );

  /// Button Label (15px, SemiBold)
  static TextStyle buttonLabel({Color color = Colors.white}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
        letterSpacing: 0.2,
      );

  /// Input Label (13px, SemiBold)
  static TextStyle inputLabel({Color color = AppColors.textDark}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.3,
      );

  /// Full TextTheme generator for ThemeData integration
  static TextTheme buildTextTheme({
    required Color textColor,
    required Color mutedColor,
  }) {
    return TextTheme(
      displayLarge: displayHero(color: textColor),
      headlineLarge: h1(color: textColor),
      headlineMedium: h2(color: textColor),
      titleLarge: h3(color: textColor),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: bodyLarge(color: textColor),
      bodyMedium: bodyMedium(color: textColor),
      bodySmall: bodySmall(color: mutedColor),
      labelLarge: buttonLabel(color: textColor),
      labelMedium: uppercaseBadge(color: textColor),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: mutedColor,
      ),
    );
  }
}
