import 'package:daymark_tracking/features/insight/data/model/daily_productivity_point_model.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';

const Object _sentinel = Object();

class WeeklyProductivityModel {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int eligibleTasks;
  final int completedTasks;
  final int completionPercentage;
  final int? previousWeekPercentage;
  final int? deltaPercentage;
  final List<DailyProductivityPointModel> days;

  const WeeklyProductivityModel({
    required this.weekStart,
    required this.weekEnd,
    required this.eligibleTasks,
    required this.completedTasks,
    required this.completionPercentage,
    this.previousWeekPercentage,
    this.deltaPercentage,
    required this.days,
  });

  factory WeeklyProductivityModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawDays =
        (json['days'] as List<dynamic>?) ?? <dynamic>[];
    return WeeklyProductivityModel(
      weekStart: DateTime.parse(json['week_start'] as String),
      weekEnd: DateTime.parse(json['week_end'] as String),
      eligibleTasks: (json['eligible_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completion_percentage'] as num?)?.toInt() ?? 0,
      previousWeekPercentage: (json['previous_week_percentage'] as num?)
          ?.toInt(),
      deltaPercentage: (json['delta_percentage'] as num?)?.toInt(),
      days: rawDays
          .whereType<Map<String, dynamic>>()
          .map(DailyProductivityPointModel.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'week_start': formatInsightDateOnly(weekStart),
      'week_end': formatInsightDateOnly(weekEnd),
      'eligible_tasks': eligibleTasks,
      'completed_tasks': completedTasks,
      'completion_percentage': completionPercentage,
      'previous_week_percentage': previousWeekPercentage,
      'delta_percentage': deltaPercentage,
      'days': days.map((DailyProductivityPointModel d) => d.toJson()).toList(),
    };
  }

  factory WeeklyProductivityModel.fromEntity(WeeklyProductivityEntity entity) {
    return WeeklyProductivityModel(
      weekStart: entity.weekStart,
      weekEnd: entity.weekEnd,
      eligibleTasks: entity.eligibleTasks,
      completedTasks: entity.completedTasks,
      completionPercentage: entity.completionPercentage,
      previousWeekPercentage: entity.previousWeekPercentage,
      deltaPercentage: entity.deltaPercentage,
      days: entity.days.map(DailyProductivityPointModel.fromEntity).toList(),
    );
  }

  WeeklyProductivityEntity toEntity() {
    return WeeklyProductivityEntity(
      weekStart: weekStart,
      weekEnd: weekEnd,
      eligibleTasks: eligibleTasks,
      completedTasks: completedTasks,
      completionPercentage: completionPercentage,
      previousWeekPercentage: previousWeekPercentage,
      deltaPercentage: deltaPercentage,
      days: days.map((DailyProductivityPointModel d) => d.toEntity()).toList(),
    );
  }

  WeeklyProductivityModel copyWith({
    DateTime? weekStart,
    DateTime? weekEnd,
    int? eligibleTasks,
    int? completedTasks,
    int? completionPercentage,
    Object? previousWeekPercentage = _sentinel,
    Object? deltaPercentage = _sentinel,
    List<DailyProductivityPointModel>? days,
  }) {
    return WeeklyProductivityModel(
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      eligibleTasks: eligibleTasks ?? this.eligibleTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      previousWeekPercentage: identical(previousWeekPercentage, _sentinel)
          ? this.previousWeekPercentage
          : previousWeekPercentage as int?,
      deltaPercentage: identical(deltaPercentage, _sentinel)
          ? this.deltaPercentage
          : deltaPercentage as int?,
      days: days ?? this.days,
    );
  }
}
