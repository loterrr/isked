import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';

/// Tactile Neo-Brutalist Bottom Sheet Modal Dialog helper.
class NeoModal {
  NeoModal._();

  static Future<T?> showBottomSheet<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    String? subtitle,
    Color backgroundColor = AppColors.creamSurface,
    Widget? primaryAction,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: AppShadows.borderLg,
            border: Border.all(color: AppColors.darkOutline, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: AppColors.darkOutline,
                offset: Offset(0, -4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top drag handle pill
                Center(
                  child: Container(
                    width: 44,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.darkOutline,
                      borderRadius: AppShadows.borderPill,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header title row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTypography.h2(
                              color: AppColors.darkOutline,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: AppTypography.bodySmall(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.darkOutline,
                        size: 24,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Child content
                Flexible(child: SingleChildScrollView(child: child)),

                if (primaryAction != null) ...[
                  const SizedBox(height: 20),
                  primaryAction,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
