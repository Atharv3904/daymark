import 'package:flutter/material.dart';

import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_day_state_badge.dart';

class CalendarMonthView extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final DateTime currentLocalDate;
  final CalendarMonthEntity? monthData;
  final ValueChanged<DateTime> onSelectDate;

  const CalendarMonthView({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.currentLocalDate,
    required this.monthData,
    required this.onSelectDate,
  });

  static const List<String> _weekdayLabels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Map<String, CalendarDaySummaryEntity> summaryByDate =
        <String, CalendarDaySummaryEntity>{
          for (final CalendarDaySummaryEntity day
              in monthData?.days ?? const <CalendarDaySummaryEntity>[])
            formatCalendarDateOnly(day.date): day,
        };

    final DateTime firstOfMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    );
    final int leadingEmpty = firstOfMonth.weekday - DateTime.monday;
    final int daysInMonth = DateUtils.getDaysInMonth(
      focusedMonth.year,
      focusedMonth.month,
    );
    final int totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    return Column(
      children: <Widget>[
        Row(
          children: _weekdayLabels
              .map(
                (String label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1,
          ),
          itemBuilder: (BuildContext context, int index) {
            final int dayNumber = index - leadingEmpty + 1;
            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox.shrink();
            }

            final DateTime cellDate = DateTime(
              focusedMonth.year,
              focusedMonth.month,
              dayNumber,
            );
            final String key = formatCalendarDateOnly(cellDate);
            final CalendarDaySummaryEntity? summary = summaryByDate[key];
            final bool isSelected = DateUtils.isSameDay(cellDate, selectedDate);
            final bool isCurrent =
                summary?.isCurrentDay ??
                DateUtils.isSameDay(cellDate, currentLocalDate);
            final CalendarDayState state =
                summary?.status ?? CalendarDayState.noScheduledTasks;
            final Color dotColor = colorForCalendarDayState(state, scheme);

            return InkWell(
              key: ValueKey<String>('calendar-month-day-$key'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelectDate(cellDate),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? scheme.primary.withValues(alpha: 0.16)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? scheme.primary
                        : (isCurrent ? scheme.secondary : Colors.transparent),
                    width: isSelected || isCurrent ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '$dayNumber',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: isSelected || isCurrent
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                          ),
                        ),
                        if (summary?.isManuallyCompleted ?? false) ...<Widget>[
                          const SizedBox(width: 2),
                          Icon(
                            Icons.verified,
                            size: 10,
                            color: Colors.green.shade600,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
