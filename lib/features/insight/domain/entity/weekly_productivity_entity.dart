import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/features/insight/domain/entity/daily_productivity_point_entity.dart';

class WeeklyProductivityEntity extends Equatable {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int eligibleTasks;
  final int completedTasks;
  final int completionPercentage;
  final int? previousWeekPercentage;
  final int? deltaPercentage;
  final List<DailyProductivityPointEntity> days;

  const WeeklyProductivityEntity({
    required this.weekStart,
    required this.weekEnd,
    required this.eligibleTasks,
    required this.completedTasks,
    required this.completionPercentage,
    this.previousWeekPercentage,
    this.deltaPercentage,
    required this.days,
  });

  @override
  List<Object?> get props => <Object?>[
    weekStart,
    weekEnd,
    eligibleTasks,
    completedTasks,
    completionPercentage,
    previousWeekPercentage,
    deltaPercentage,
    days,
  ];
}
