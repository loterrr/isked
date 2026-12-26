import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';

class NeoTabItem {
  final String label;
  final IconData? icon;

  const NeoTabItem({required this.label, this.icon});
}

/// Neo-Brutalist Segmented Tab Bar / Navigation strip.
class NeoTabs extends StatelessWidget {
  final List<NeoTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final Color activeColor;

  const NeoTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.activeColor = AppColors.brightYellow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.creamSurface,
        borderRadius: AppShadows.borderPill,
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
        children: List.generate(tabs.length, (index) {
          final isSelected = index == selectedIndex;
          final item = tabs[index];

          return GestureDetector(
            onTap: () => onTabSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? activeColor : Colors.transparent,
                borderRadius: AppShadows.borderPill,
                border: isSelected
                    ? Border.all(color: AppColors.darkOutline, width: 1.5)
                    : Border.all(color: Colors.transparent, width: 1.5),
              ),
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    Icon(item.icon, size: 16, color: AppColors.darkOutline),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    item.label,
                    style: AppTypography.uppercaseBadge(
                      color: AppColors.darkOutline,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
