import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class CalendarDayDetailEntity extends Equatable {
  final CalendarDaySummaryEntity summary;
  final String timezone;
  final DateTime currentLocalDate;
  final List<TaskEntity> tasks;
  final DateTime? manualCompletionAt;

  const CalendarDayDetailEntity({
    required this.summary,
    required this.timezone,
    required this.currentLocalDate,
    required this.tasks,
    this.manualCompletionAt,
  });

  @override
  List<Object?> get props => <Object?>[
    summary,
    timezone,
    currentLocalDate,
    tasks,
    manualCompletionAt,
  ];
}
