import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../date_helpers.dart';
import '../strings.dart';
import '../theme.dart';

/// Mon-Sun strip with arrows, date circles and a dot under days with lessons.
class WeekStrip extends StatelessWidget {
  final DateTime monday;
  final DateTime selected;
  final bool highlightSelected;
  final bool Function(DateTime) hasLessons;
  final ValueChanged<DateTime> onTap;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const WeekStrip({
    super.key,
    required this.monday,
    required this.selected,
    required this.highlightSelected,
    required this.hasLessons,
    required this.onTap,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final today = DateTime.now();

    Widget arrow(IconData icon, String tip, VoidCallback onTap) => Tooltip(
      message: tip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 44,
          child: Icon(icon, size: 20, color: c.onSurfaceVariant),
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.xs, vertical: Sp.sm),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Rd.lg),
      ),
      child: Row(
        children: [
          arrow(Icons.chevron_left, t('prevWeek'), onPrevious),
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Builder(builder: (context) {
                final day = DateTime(monday.year, monday.month, monday.day + i);
                final isSelected = highlightSelected && sameDay(day, selected);
                final isToday = sameDay(day, today);
                final dayName = cap(
                  DateFormat('E', kLocale).format(day).replaceAll('.', ''),
                );
                return InkWell(
                  borderRadius: BorderRadius.circular(Rd.base),
                  onTap: () => onTap(day),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dayName,
                          style: T.labelSm.copyWith(color: c.onSurfaceVariant),
                        ),
                        const SizedBox(height: Sp.xs),
                        AnimatedContainer(
                          duration: Mo.state,
                          curve: Mo.stateCurve,
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? c.primary : Colors.transparent,
                            border: isToday && !isSelected
                                ? Border.all(color: c.primary, width: 1.5)
                                : null,
                          ),
                          child: Text(
                            '${day.day}',
                            style: T.labelLg.copyWith(
                              color: isSelected
                                  ? c.onPrimary
                                  : isToday
                                  ? c.primary
                                  : c.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasLessons(day)
                                ? (isSelected ? c.primary : c.outline)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          arrow(Icons.chevron_right, t('nextWeek'), onNext),
        ],
      ),
    );
  }
}
