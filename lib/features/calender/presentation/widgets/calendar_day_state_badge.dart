import 'package:flutter/material.dart';

import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';

Color colorForCalendarDayState(CalendarDayState state, ColorScheme scheme) {
  return switch (state) {
    CalendarDayState.completed => Colors.green.shade600,
    CalendarDayState.partial => Colors.amber.shade700,
    CalendarDayState.pending => scheme.primary,
    CalendarDayState.missed => scheme.error,
    CalendarDayState.noScheduledTasks => scheme.outline,
  };
}

String labelForCalendarDayState(
  CalendarDayState state,
  CalendarCompletionSource source,
) {
  return switch (state) {
    CalendarDayState.completed =>
      source == CalendarCompletionSource.manual
          ? 'Completed (Manual)'
          : 'Completed',
    CalendarDayState.partial => 'Partial',
    CalendarDayState.pending => 'Pending',
    CalendarDayState.missed => 'Missed',
    CalendarDayState.noScheduledTasks => 'No Scheduled Tasks',
  };
}

class CalendarDayStateBadge extends StatelessWidget {
  final CalendarDayState status;
  final CalendarCompletionSource completionSource;

  const CalendarDayStateBadge({
    super.key,
    required this.status,
    required this.completionSource,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color color = colorForCalendarDayState(status, scheme);
    final String label = labelForCalendarDayState(status, completionSource);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(_iconForState(status, completionSource), size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  IconData _iconForState(
    CalendarDayState state,
    CalendarCompletionSource source,
  ) {
    return switch (state) {
      CalendarDayState.completed =>
        source == CalendarCompletionSource.manual
            ? Icons.verified_outlined
            : Icons.check_circle_outline,
      CalendarDayState.partial => Icons.timelapse_rounded,
      CalendarDayState.pending => Icons.radio_button_unchecked,
      CalendarDayState.missed => Icons.error_outline,
      CalendarDayState.noScheduledTasks => Icons.remove_circle_outline,
    };
  }
}
