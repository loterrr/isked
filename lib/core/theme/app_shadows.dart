import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Neo-Brutalist Tactile Offset Shadows & Border Styles.
class AppShadows {
  AppShadows._();

  /// Standard Neo-Brutalist hard shadow (4px offset down-right, zero blur)
  static List<BoxShadow> hardShadow({
    Color shadowColor = AppColors.darkOutline,
    double offset = 4.0,
  }) {
    return [
      BoxShadow(
        color: shadowColor,
        offset: Offset(offset, offset),
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
  }

  /// Small tactile shadow (2px offset) for pressed states or small elements
  static List<BoxShadow> smallHardShadow({
    Color shadowColor = AppColors.darkOutline,
  }) {
    return hardShadow(shadowColor: shadowColor, offset: 2.0);
  }

  /// Prominent tactile shadow (6px offset) for elevated hero cards or modal dialogs
  static List<BoxShadow> largeHardShadow({
    Color shadowColor = AppColors.darkOutline,
  }) {
    return hardShadow(shadowColor: shadowColor, offset: 6.0);
  }

  /// Standard Dark Outline Border
  static Border neoBorder({
    Color borderColor = AppColors.darkOutline,
    double width = 2.0,
  }) {
    return Border.all(color: borderColor, width: width);
  }

  /// Standard Corner Radii
  static const double radiusSm = 12.0;
  static const double radiusMd = 20.0;
  static const double radiusLg = 24.0;
  static const double radiusPill = 999.0;

  static BorderRadius get borderSm => BorderRadius.circular(radiusSm);
  static BorderRadius get borderMd => BorderRadius.circular(radiusMd);
  static BorderRadius get borderLg => BorderRadius.circular(radiusLg);
  static BorderRadius get borderPill => BorderRadius.circular(radiusPill);
}
