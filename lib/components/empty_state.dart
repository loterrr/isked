import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';

/// Reusable Neo-Brutalist Empty & Error State component.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final Color accentColor;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool isError;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.accentColor = AppColors.coralOrange,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final effectiveAccent = isError
        ? (isDark ? AppColors.dangerDark : AppColors.danger)
        : accentColor;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: outlineColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: outlineColor,
                offset: const Offset(4, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Badge
              if (badgeText != null || isError)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: effectiveAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: effectiveAccent, width: 1.2),
                  ),
                  child: Text(
                    badgeText ?? (isError ? 'ERROR OCCURRED ✦' : 'NOTICE ✦'),
                    style: GoogleFonts.fredoka(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark && effectiveAccent == AppColors.tealMint
                          ? AppColors.tealMint
                          : (isDark ? effectiveAccent : AppColors.darkOutline),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

              // Icon container
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: effectiveAccent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: effectiveAccent, width: 2),
                ),
                child: Icon(icon, size: 36, color: effectiveAccent),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                  letterSpacing: -0.2,
                ),
              ),

              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    color: mutedColor,
                    height: 1.4,
                  ),
                ),
              ],

              // Actions
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onAction!();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: effectiveAccent,
                      foregroundColor: effectiveAccent == AppColors.brightYellow
                          ? AppColors.darkOutline
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: outlineColor, width: 2),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      actionLabel!,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],

              if (secondaryActionLabel != null &&
                  onSecondaryAction != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onSecondaryAction!();
                  },
                  child: Text(
                    secondaryActionLabel!,
                    style: GoogleFonts.fredoka(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
