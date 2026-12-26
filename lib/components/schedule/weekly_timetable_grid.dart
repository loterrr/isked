import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/time_utils.dart';

/// Full interactive 2D University Matrix Timetable Grid that fits 100% to screen without scrolling.
class WeeklyTimetableGrid extends StatelessWidget {
  final List<ScheduleEntry> entries;
  final bool use24h;
  final bool includeSaturday;
  final bool includeSunday;

  const WeeklyTimetableGrid({
    super.key,
    required this.entries,
    this.use24h = false,
    this.includeSaturday = true,
    this.includeSunday = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavy : AppColors.warmCream;
    final gridLineColor = (isDark ? AppColors.warmCream : AppColors.darkOutline)
        .withValues(alpha: 0.15);
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    // 1. Determine active days to render (Mon–Fri by default, expand if Sat/Sun have classes)
    final days = <int>[1, 2, 3, 4, 5];
    final hasSaturdayClasses = entries.any((e) => e.dayOfWeek == 6);
    final hasSundayClasses = entries.any((e) => e.dayOfWeek == 7);

    if (includeSaturday || hasSaturdayClasses) days.add(6);
    if (includeSunday || hasSundayClasses) days.add(7);

    // 2. Determine smart hour range from schedule entries
    int startHour = 7;
    int endHour = 19; // 7 PM

    if (entries.isNotEmpty) {
      int minHour = 24;
      int maxHour = 0;

      for (final e in entries) {
        final startMin = _parseTimeToMinutes(e.startTime);
        final endMin = _parseTimeToMinutes(e.endTime);
        if (startMin != null) minHour = min(minHour, startMin ~/ 60);
        if (endMin != null) maxHour = max(maxHour, (endMin + 59) ~/ 60);
      }

      if (minHour < 24 && maxHour > 0) {
        startHour = max(6, minHour); // Start at most 6 AM
        endHour = min(
          22,
          max(maxHour, startHour + 7),
        ); // Span at least 7 hours, at most 10 PM
      }
    }

    final totalHours = max(endHour - startHour, 6);
    const timeAxisWidth = 38.0;
    const headerHeight = 36.0;

    final now = DateTime.now();
    final todayWeekday = now.weekday;
    final currentMinutes = now.hour * 60 + now.minute;
    final startMinutes = startHour * 60;
    final endMinutes = endHour * 60;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;

        final gridWidth = availableWidth - timeAxisWidth;
        final gridHeight = max(availableHeight - headerHeight, 200.0);

        final dayColumnWidth = gridWidth / days.length;
        final hourRowHeight = gridHeight / totalHours;

        return Container(
          color: bgColor,
          child: Column(
            children: [
              // Top Row: TIME Axis label + Day Column Headers
              Container(
                height: headerHeight,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.deepNavySurface
                      : AppColors.creamSurface,
                  border: Border(
                    bottom: BorderSide(color: outlineColor, width: 2.0),
                  ),
                ),
                child: Row(
                  children: [
                    // Corner label
                    Container(
                      width: timeAxisWidth,
                      height: headerHeight,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: outlineColor, width: 2.0),
                        ),
                      ),
                      child: Text(
                        'TIME',
                        style: GoogleFonts.fredoka(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: mutedColor,
                        ),
                      ),
                    ),

                    // Day Headers (evenly distributed across screen width)
                    ...days.map((dayNum) {
                      final isToday = dayNum == todayWeekday;
                      final dayName = _dayShortName(dayNum);

                      return Container(
                        width: dayColumnWidth,
                        height: headerHeight,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isToday
                              ? (isDark
                                    ? AppColors.coralOrange.withValues(
                                        alpha: 0.22,
                                      )
                                    : const Color(0xFFFFEBE6))
                              : Colors.transparent,
                          border: Border(
                            right: BorderSide(color: gridLineColor, width: 1.0),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              dayName,
                              style: GoogleFonts.fredoka(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? AppColors.coralOrange
                                    : textColor,
                              ),
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 3),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: AppColors.coralOrange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // Main Fit-to-Screen Grid Area (Zero Scroll)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time Axis Column
                    Container(
                      width: timeAxisWidth,
                      height: gridHeight,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.deepNavySurface
                            : AppColors.creamSurface,
                        border: Border(
                          right: BorderSide(color: outlineColor, width: 2.0),
                        ),
                      ),
                      child: Stack(
                        children: List.generate(totalHours, (index) {
                          final hour = startHour + index;
                          final timeStr = use24h
                              ? hour.toString().padLeft(2, '0')
                              : '${hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour)}${hour >= 12 ? 'P' : 'A'}';

                          return Positioned(
                            top: index * hourRowHeight,
                            left: 0,
                            right: 3,
                            child: Container(
                              alignment: Alignment.topRight,
                              padding: const EdgeInsets.only(top: 1),
                              child: Text(
                                timeStr,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: mutedColor,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    // Grid Columns & Positioned Class Blocks
                    Expanded(
                      child: SizedBox(
                        height: gridHeight,
                        child: Stack(
                          children: [
                            // 1. Grid horizontal & vertical lines
                            _buildGridLines(
                              totalHours,
                              days.length,
                              hourRowHeight,
                              dayColumnWidth,
                              gridLineColor,
                            ),

                            // 2. Class Blocks positioned accurately in 2D space
                            ...entries.map((entry) {
                              return _buildClassBlock(
                                context,
                                entry,
                                days,
                                startHour,
                                hourRowHeight,
                                dayColumnWidth,
                                isDark,
                              );
                            }),

                            // 3. Live Current Time Indicator
                            if (currentMinutes >= startMinutes &&
                                currentMinutes <= endMinutes)
                              _buildLiveTimeIndicator(
                                now,
                                days,
                                currentMinutes - startMinutes,
                                hourRowHeight,
                                dayColumnWidth,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGridLines(
    int totalHours,
    int totalDays,
    double hourRowHeight,
    double dayColumnWidth,
    Color gridLineColor,
  ) {
    return Stack(
      children: [
        // Horizontal hour divider lines
        for (int i = 0; i <= totalHours; i++)
          Positioned(
            top: i * hourRowHeight,
            left: 0,
            right: 0,
            child: Divider(height: 1, thickness: 1, color: gridLineColor),
          ),

        // Vertical day divider lines
        for (int j = 0; j <= totalDays; j++)
          Positioned(
            left: j * dayColumnWidth,
            top: 0,
            bottom: 0,
            child: Container(width: 1, color: gridLineColor),
          ),
      ],
    );
  }

  Widget _buildClassBlock(
    BuildContext context,
    ScheduleEntry entry,
    List<int> days,
    int startHour,
    double hourRowHeight,
    double dayColumnWidth,
    bool isDark,
  ) {
    final dayIndex = days.indexOf(entry.dayOfWeek);
    if (dayIndex == -1) return const SizedBox.shrink();

    final startMinutes = _parseTimeToMinutes(entry.startTime);
    final endMinutes = _parseTimeToMinutes(entry.endTime);
    if (startMinutes == null || endMinutes == null) {
      return const SizedBox.shrink();
    }

    final gridStartMinutes = startHour * 60;
    final topOffset =
        ((startMinutes - gridStartMinutes) / 60.0) * hourRowHeight;
    final durationMinutes = endMinutes - startMinutes;
    final blockHeight = (durationMinutes / 60.0) * hourRowHeight;
    final leftOffset = dayIndex * dayColumnWidth;

    final entryColor = Color(entry.color);

    return Positioned(
      left: leftOffset + 1.5,
      top: topOffset + 1.0,
      width: max(dayColumnWidth - 3.0, 10.0),
      height: max(blockHeight - 2.0, 16.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/event/${entry.id}'),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            decoration: BoxDecoration(
              color: isDark
                  ? entryColor.withValues(alpha: 0.35)
                  : entryColor.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: entryColor, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Subject Title
                Flexible(
                  child: Text(
                    entry.title,
                    maxLines: blockHeight > 38 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.fredoka(
                      fontSize: blockHeight > 45 ? 10 : 8.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.text,
                      height: 1.05,
                    ),
                  ),
                ),

                // Location / Room (shown if block is tall enough)
                if (blockHeight >= 36 &&
                    entry.location != null &&
                    entry.location!.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    entry.location!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : AppColors.textMuted,
                    ),
                  ),
                ],

                // Time (shown if block is taller)
                if (blockHeight >= 52) ...[
                  const SizedBox(height: 1),
                  Text(
                    TimeUtils.formatTimeRange(
                      entry.startTime,
                      entry.endTime,
                      use24h: use24h,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 7.0,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white60 : AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveTimeIndicator(
    DateTime now,
    List<int> days,
    int minutesSinceStart,
    double hourRowHeight,
    double dayColumnWidth,
  ) {
    final dayIndex = days.indexOf(now.weekday);
    if (dayIndex == -1) return const SizedBox.shrink();

    final topOffset = (minutesSinceStart / 60.0) * hourRowHeight;
    final leftOffset = dayIndex * dayColumnWidth;

    return Positioned(
      left: leftOffset,
      top: topOffset,
      width: dayColumnWidth,
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.coralOrange,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(child: Container(height: 1.5, color: AppColors.coralOrange)),
        ],
      ),
    );
  }

  static int? _parseTimeToMinutes(String timeStr) {
    final parts = timeStr.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }

  static String _dayShortName(int dayOfWeek) {
    switch (dayOfWeek) {
      case 1:
        return 'MON';
      case 2:
        return 'TUE';
      case 3:
        return 'WED';
      case 4:
        return 'THU';
      case 5:
        return 'FRI';
      case 6:
        return 'SAT';
      case 7:
        return 'SUN';
      default:
        return 'DAY';
    }
  }
}
