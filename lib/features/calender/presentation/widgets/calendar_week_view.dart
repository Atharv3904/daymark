import 'package:flutter/material.dart';

import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_day_state_badge.dart';

class CalendarWeekView extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime currentLocalDate;
  final CalendarWeekEntity? weekData;
  final ValueChanged<DateTime> onSelectDate;

  const CalendarWeekView({
    super.key,
    required this.selectedDate,
    required this.currentLocalDate,
    required this.weekData,
    required this.onSelectDate,
  });

  static const List<String> _weekdayShort = <String>[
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
    final DateTime monday = selectedDate.subtract(
      Duration(days: selectedDate.weekday - DateTime.monday),
    );
    final Map<String, CalendarDaySummaryEntity> summaryByDate =
        <String, CalendarDaySummaryEntity>{
          for (final CalendarDaySummaryEntity day
              in weekData?.days ?? const <CalendarDaySummaryEntity>[])
            formatCalendarDateOnly(day.date): day,
        };

    return Row(
      children: List<Widget>.generate(7, (int index) {
        final DateTime dayDate = DateTime(
          monday.year,
          monday.month,
          monday.day + index,
        );
        final String key = formatCalendarDateOnly(dayDate);
        final CalendarDaySummaryEntity? summary = summaryByDate[key];
        final bool isSelected = DateUtils.isSameDay(dayDate, selectedDate);
        final bool isCurrent =
            summary?.isCurrentDay ??
            DateUtils.isSameDay(dayDate, currentLocalDate);
        final CalendarDayState status =
            summary?.status ?? CalendarDayState.noScheduledTasks;
        final Color dotColor = colorForCalendarDayState(status, scheme);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              key: ValueKey<String>('calendar-week-day-$key'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelectDate(dayDate),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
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
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _weekdayShort[index],
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dayDate.day}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSelected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                      ),
                    ),
                    if (summary?.completionPercentage != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        '${summary!.completionPercentage}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
