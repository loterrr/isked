import 'package:flutter/material.dart';
import 'package:isked/core/theme/app_colors.dart';

/// Seven-day selector, with scrolling when space is too narrow for accessible targets.
class WeeklyCalendarWidget extends StatelessWidget {
  final int selectedDayOfWeek;
  final Set<int> daysWithClasses;
  final ValueChanged<int> onDaySelected;
  const WeeklyCalendarWidget({
    super.key,
    required this.selectedDayOfWeek,
    this.daysWithClasses = const {},
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return Material(
      color: dark ? AppColors.surfaceDark : AppColors.creamSurface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: constraints.maxWidth < 336 ? 336 : constraints.maxWidth,
            child: Row(
              children: List.generate(7, (index) {
                final day = index + 1;
                final date = DateTime(
                  monday.year,
                  monday.month,
                  monday.day + index,
                );
                final selected = day == selectedDayOfWeek;
                final today = day == now.weekday;
                final hasClass = daysWithClasses.contains(day);
                final foreground = selected || today
                    ? AppColors.text
                    : dark
                    ? AppColors.textDark
                    : AppColors.text;
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected,
                    excludeSemantics: true,
                    label:
                        '${names[index]}, ${date.day}${today ? ', today' : ''}${hasClass ? ', has classes' : ', no classes'}',
                    child: InkWell(
                      onTap: () => onDaySelected(day),
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.brightYellow
                              : today
                              ? AppColors.tealMint
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              labels[index],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hasClass
                                    ? foreground
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
