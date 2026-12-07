import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';

class CalendarWeekEntity extends Equatable {
  final DateTime weekStart;
  final DateTime weekEnd;
  final String timezone;
  final DateTime currentLocalDate;
  final List<CalendarDaySummaryEntity> days;

  const CalendarWeekEntity({
    required this.weekStart,
    required this.weekEnd,
    required this.timezone,
    required this.currentLocalDate,
    required this.days,
  });

  @override
  List<Object?> get props => <Object?>[
    weekStart,
    weekEnd,
    timezone,
    currentLocalDate,
    days,
  ];
}
