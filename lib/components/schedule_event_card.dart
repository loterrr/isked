import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/components/neo_brutalist/neo_badge.dart';
import 'package:isked/components/attendance/attendance_selector.dart';

/// Compact tactile event card for schedule lists and grids.
class ScheduleEventCard extends StatelessWidget {
  final ScheduleEntry event;
  final bool use24h;
  final bool isCompact;
  final bool isCurrent;
  final String? dateStr; // e.g. "2026-08-13" to show attendance selector
  final VoidCallback? onTap;

  const ScheduleEventCard({
    super.key,
    required this.event,
    this.use24h = false,
    this.isCompact = false,
    this.isCurrent = false,
    this.dateStr,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final eventColor = Color(event.color);
    final bgColor = isCurrent
        ? (isDark
              ? AppColors.coralOrange.withValues(alpha: 0.2)
              : AppColors.brightYellow)
        : (isDark ? AppColors.deepNavySurface : AppColors.creamSurface);
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          padding: EdgeInsets.all(isCompact ? AppSpacing.md : AppSpacing.lg),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: borderColor, width: 2.0),
            boxShadow: [
              BoxShadow(
                color: borderColor,
                offset: const Offset(3.5, 3.5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Event Color Accent Pillar
                  Container(
                    width: 6,
                    height: isCompact ? 36 : 46,
                    decoration: BoxDecoration(
                      color: eventColor,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Title & Time/Location
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Hero(
                          tag: 'event-title-${event.id}',
                          child: Material(
                            type: MaterialType.transparency,
                            child: Text(
                              event.title,
                              style: GoogleFonts.fredoka(
                                fontSize: isCompact ? 15 : 17,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: mutedColor,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _subtitle(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: isCompact ? 12 : 13,
                                  fontWeight: FontWeight.w500,
                                  color: mutedColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Category Badge or Active Tag
                  if (isCurrent)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: NeoBadge(
                        label: 'LIVE',
                        color: NeoBadgeColor.coral,
                      ),
                    )
                  else if (event.category.isNotEmpty && !isCompact)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: NeoBadge(
                        label: event.category.toUpperCase(),
                        color: NeoBadgeColor.surface,
                      ),
                    ),
                ],
              ),
              if (dateStr != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: AttendanceSelector(
                    entryId: event.id,
                    dateStr: dateStr!,
                    compact: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle() {
    final timeRange = TimeUtils.formatTimeRange(
      event.startTime,
      event.endTime,
      use24h: use24h,
    );
    if (event.location != null && event.location!.isNotEmpty) {
      return '$timeRange · ${event.location}';
    }
    return timeRange;
  }
}
