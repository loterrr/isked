import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/components/neo_brutalist/isked_logo.dart';

/// Cream schedule poster; includes all seven days when weekend classes exist.
class ThemedSchedulePoster extends StatelessWidget {
  final List<ScheduleEntry> entries;
  final String scheduleTitle;
  final bool use24h;

  const ThemedSchedulePoster({
    super.key,
    required this.entries,
    required this.scheduleTitle,
    this.use24h = false,
  });

  static const _canvasColor = Color(0xFFFAF6EE);
  static const _textColor = Color(0xFF1E293B);
  static const _borderColor = Color(0xFF1E293B);
  static const _headerBadgeColor = Color(0xFFFF5A36);

  @override
  Widget build(BuildContext context) {
    const dayNames = {
      1: 'MON',
      2: 'TUE',
      3: 'WED',
      4: 'THU',
      5: 'FRI',
      6: 'SAT',
      7: 'SUN',
    };
    final dayCount = entries.any((e) => e.dayOfWeek > 5) ? 7 : 5;

    final visibleEntries = entries
        .where((e) => e.dayOfWeek >= 1 && e.dayOfWeek <= 7)
        .toList();

    return Container(
      width: dayCount == 7 ? 1344 : 960,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: _canvasColor,
        border: Border.all(color: _borderColor, width: 3.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _headerBadgeColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _borderColor, width: 2),
                          ),
                          child: Text(
                            'CLASSES & INTERNSHIP / OJT',
                            style: GoogleFonts.fredoka(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'iSked Timetable',
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _textColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      scheduleTitle.isEmpty
                          ? 'Classes & Internship / OJT Schedule'
                          : scheduleTitle,
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: _textColor,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${visibleEntries.length} classes · Monday – ${dayCount == 7 ? 'Sunday' : 'Friday'}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),

              // Decorative Calendar Mark
              const IskedCalendarLogo(size: 48),
            ],
          ),

          const SizedBox(height: 16),
          Container(height: 2.5, color: _borderColor),
          const SizedBox(height: 16),

          // Weekly grid, including weekends when present.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(dayCount, (index) {
              final dayNum = index + 1; // 1=Mon..5=Fri
              final dayLabel = dayNames[dayNum]!;

              final dayEvents =
                  entries.where((e) => e.dayOfWeek == dayNum).toList()
                    ..sort((a, b) => a.startTime.compareTo(b.startTime));

              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == dayCount - 1 ? 0 : 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Day Header Pill
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: _borderColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          dayLabel,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Day Class Cards or Empty Box
                      if (dayEvents.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 24,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _borderColor.withValues(alpha: 0.15),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Free Day',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _textColor.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                        )
                      else
                        Column(
                          children: dayEvents
                              .map((event) => _buildEventCard(event))
                              .toList(),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 16),
          Container(height: 2.5, color: _borderColor),
          const SizedBox(height: 12),

          // Footer Watermark
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '✦ iSked Weekly Timetable',
                style: GoogleFonts.fredoka(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _textColor.withValues(alpha: 0.6),
                ),
              ),
              Text(
                'iSked',
                style: GoogleFonts.fredoka(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _textColor.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(ScheduleEntry event) {
    final eventColor = Color(event.color);
    final timeStr = TimeUtils.formatTimeRange(
      event.startTime,
      event.endTime,
      use24h: use24h,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: _borderColor,
            offset: const Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Class Category Badge & Color Accent
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: eventColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: _borderColor, width: 1),
                ),
              ),
              const SizedBox(width: 4),
              if (event.category.isNotEmpty)
                Expanded(
                  child: Text(
                    _categoryDisplay(event.category),
                    style: GoogleFonts.fredoka(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: eventColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),

          // Subject Title
          Text(
            event.title,
            style: GoogleFonts.fredoka(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _textColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),

          // Time
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 11,
                color: _textColor.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  timeStr,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: _textColor.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ],
          ),

          // Location (Room)
          if (event.location != null && event.location!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 11,
                  color: _textColor.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    event.location!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: _textColor.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Instructor
          if (event.instructor != null && event.instructor!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 11,
                  color: _textColor.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    event.instructor!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: _textColor.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _categoryDisplay(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('intern') ||
        cat.contains('ojt') ||
        cat.contains('practicum') ||
        cat.contains('duty') ||
        cat.contains('shift')) {
      return '💼 INTERNSHIP / OJT';
    }
    if (cat.startsWith('lab')) return '🧪 LAB';
    if (cat.startsWith('lec') || cat.startsWith('class')) return '🎓 CLASS';
    return cat.toUpperCase();
  }
}
