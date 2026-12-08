import 'package:daymark_tracking/features/insight/data/model/daily_productivity_point_model.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';

const Object _sentinel = Object();

class HeatmapDayModel {
  final DateTime date;
  final int eligibleTasks;
  final int completedTasks;
  final int? completionPercentage;
  final bool isProductive;

  const HeatmapDayModel({
    required this.date,
    required this.eligibleTasks,
    required this.completedTasks,
    this.completionPercentage,
    required this.isProductive,
  });

  factory HeatmapDayModel.fromJson(Map<String, dynamic> json) {
    return HeatmapDayModel(
      date: DateTime.parse(json['date'] as String),
      eligibleTasks: (json['eligible_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      completionPercentage: (json['completion_percentage'] as num?)?.toInt(),
      isProductive: (json['is_productive'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': formatInsightDateOnly(date),
      'eligible_tasks': eligibleTasks,
      'completed_tasks': completedTasks,
      'completion_percentage': completionPercentage,
      'is_productive': isProductive,
    };
  }

  factory HeatmapDayModel.fromEntity(HeatmapDayEntity entity) {
    return HeatmapDayModel(
      date: entity.date,
      eligibleTasks: entity.eligibleTasks,
      completedTasks: entity.completedTasks,
      completionPercentage: entity.completionPercentage,
      isProductive: entity.isProductive,
    );
  }

  HeatmapDayEntity toEntity() {
    return HeatmapDayEntity(
      date: date,
      eligibleTasks: eligibleTasks,
      completedTasks: completedTasks,
      completionPercentage: completionPercentage,
      isProductive: isProductive,
    );
  }

  HeatmapDayModel copyWith({
    DateTime? date,
    int? eligibleTasks,
    int? completedTasks,
    Object? completionPercentage = _sentinel,
    bool? isProductive,
  }) {
    return HeatmapDayModel(
      date: date ?? this.date,
      eligibleTasks: eligibleTasks ?? this.eligibleTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      completionPercentage: identical(completionPercentage, _sentinel)
          ? this.completionPercentage
          : completionPercentage as int?,
      isProductive: isProductive ?? this.isProductive,
    );
  }
}
