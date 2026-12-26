import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';

/// Playful Neo-Brutalist Tooltip / Banner box.
class NeoTooltip extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color backgroundColor;
  final VoidCallback? onClose;

  const NeoTooltip({
    super.key,
    required this.text,
    this.icon = Icons.lightbulb_rounded,
    this.backgroundColor = AppColors.brightYellow,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppShadows.borderMd,
        border: Border.all(color: AppColors.darkOutline, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: AppColors.darkOutline,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.darkOutline),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTypography.bodySmall(
                color: AppColors.darkOutline,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (onClose != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onClose,
              child: const Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.darkOutline,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
