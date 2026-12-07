import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';

class CalendarMonthEntity extends Equatable {
  final int year;
  final int month;
  final String timezone;
  final DateTime currentLocalDate;
  final List<CalendarDaySummaryEntity> days;

  const CalendarMonthEntity({
    required this.year,
    required this.month,
    required this.timezone,
    required this.currentLocalDate,
    required this.days,
  });

  @override
  List<Object?> get props => <Object?>[
    year,
    month,
    timezone,
    currentLocalDate,
    days,
  ];
}
