import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';

enum NeoBadgeColor { coral, yellow, mint, pink, blue, purple, navy, surface }

/// Chunky rounded pill badge & tag component.
class NeoBadge extends StatelessWidget {
  final String label;
  final NeoBadgeColor color;
  final IconData? icon;
  final bool isUppercase;
  final VoidCallback? onTap;

  const NeoBadge({
    super.key,
    required this.label,
    this.color = NeoBadgeColor.yellow,
    this.icon,
    this.isUppercase = true,
    this.onTap,
  });

  Color get _backgroundColor {
    switch (color) {
      case NeoBadgeColor.coral:
        return AppColors.coralOrange;
      case NeoBadgeColor.yellow:
        return AppColors.brightYellow;
      case NeoBadgeColor.mint:
        return AppColors.tealMint;
      case NeoBadgeColor.pink:
        return AppColors.pinkRose;
      case NeoBadgeColor.blue:
        return AppColors.softBlue;
      case NeoBadgeColor.purple:
        return AppColors.lavenderPurple;
      case NeoBadgeColor.navy:
        return AppColors.deepNavy;
      case NeoBadgeColor.surface:
        return AppColors.creamSurface;
    }
  }

  Color get _textColor {
    switch (color) {
      case NeoBadgeColor.navy:
      case NeoBadgeColor.coral:
      case NeoBadgeColor.pink:
      case NeoBadgeColor.purple:
        return Colors.white;
      case NeoBadgeColor.yellow:
      case NeoBadgeColor.mint:
      case NeoBadgeColor.blue:
      case NeoBadgeColor.surface:
        return AppColors.darkOutline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = isUppercase
        ? AppTypography.uppercaseBadge(color: _textColor)
        : AppTypography.bodySmall(
            color: _textColor,
          ).copyWith(fontWeight: FontWeight.w700);

    Widget badgeContent = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: AppShadows.borderPill,
        border: Border.all(color: AppColors.darkOutline, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: _textColor),
            const SizedBox(width: 4),
          ],
          Text(isUppercase ? label.toUpperCase() : label, style: textStyle),
        ],
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: badgeContent);
    }

    return badgeContent;
  }
}
