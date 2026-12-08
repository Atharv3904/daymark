import 'package:daymark_tracking/features/insight/domain/entity/daily_productivity_point_entity.dart';

const Object _sentinel = Object();

String formatInsightDateOnly(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class DailyProductivityPointModel {
  final DateTime date;
  final String dayLabel;
  final int eligibleTasks;
  final int completedTasks;
  final int? completionPercentage;
  final bool isProductive;

  const DailyProductivityPointModel({
    required this.date,
    required this.dayLabel,
    required this.eligibleTasks,
    required this.completedTasks,
    this.completionPercentage,
    required this.isProductive,
  });

  factory DailyProductivityPointModel.fromJson(Map<String, dynamic> json) {
    return DailyProductivityPointModel(
      date: DateTime.parse(json['date'] as String),
      dayLabel: (json['day_label'] as String?) ?? '',
      eligibleTasks: (json['eligible_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      completionPercentage: (json['completion_percentage'] as num?)?.toInt(),
      isProductive: (json['is_productive'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': formatInsightDateOnly(date),
      'day_label': dayLabel,
      'eligible_tasks': eligibleTasks,
      'completed_tasks': completedTasks,
      'completion_percentage': completionPercentage,
      'is_productive': isProductive,
    };
  }

  factory DailyProductivityPointModel.fromEntity(
    DailyProductivityPointEntity entity,
  ) {
    return DailyProductivityPointModel(
      date: entity.date,
      dayLabel: entity.dayLabel,
      eligibleTasks: entity.eligibleTasks,
      completedTasks: entity.completedTasks,
      completionPercentage: entity.completionPercentage,
      isProductive: entity.isProductive,
    );
  }

  DailyProductivityPointEntity toEntity() {
    return DailyProductivityPointEntity(
      date: date,
      dayLabel: dayLabel,
      eligibleTasks: eligibleTasks,
      completedTasks: completedTasks,
      completionPercentage: completionPercentage,
      isProductive: isProductive,
    );
  }

  DailyProductivityPointModel copyWith({
    DateTime? date,
    String? dayLabel,
    int? eligibleTasks,
    int? completedTasks,
    Object? completionPercentage = _sentinel,
    bool? isProductive,
  }) {
    return DailyProductivityPointModel(
      date: date ?? this.date,
      dayLabel: dayLabel ?? this.dayLabel,
      eligibleTasks: eligibleTasks ?? this.eligibleTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      completionPercentage: identical(completionPercentage, _sentinel)
          ? this.completionPercentage
          : completionPercentage as int?,
      isProductive: isProductive ?? this.isProductive,
    );
  }
}
