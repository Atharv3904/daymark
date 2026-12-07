import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/task/data/model/task_model.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

const Object _sentinel = Object();

class CalendarDayDetailModel {
  final CalendarDaySummaryModel summary;
  final String timezone;
  final DateTime currentLocalDate;
  final List<TaskModel> tasks;
  final DateTime? manualCompletionAt;

  const CalendarDayDetailModel({
    required this.summary,
    required this.timezone,
    required this.currentLocalDate,
    required this.tasks,
    this.manualCompletionAt,
  });

  factory CalendarDayDetailModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTasks =
        (json['tasks'] as List<dynamic>?) ?? <dynamic>[];
    final String? rawManualAt = json['manual_completion_at'] as String?;

    return CalendarDayDetailModel(
      summary: CalendarDaySummaryModel.fromJson(
        (json['summary'] as Map<String, dynamic>?) ?? json,
      ),
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      currentLocalDate: DateTime.parse(json['current_local_date'] as String),
      tasks: rawTasks
          .whereType<Map<String, dynamic>>()
          .map(TaskModel.fromJson)
          .toList(),
      manualCompletionAt: rawManualAt != null
          ? DateTime.parse(rawManualAt)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'summary': summary.toJson(),
      'timezone': timezone,
      'current_local_date': formatCalendarDateOnly(currentLocalDate),
      'tasks': tasks.map((TaskModel t) => t.toJson()).toList(),
      'manual_completion_at': manualCompletionAt?.toIso8601String(),
    };
  }

  factory CalendarDayDetailModel.fromEntity(CalendarDayDetailEntity entity) {
    return CalendarDayDetailModel(
      summary: CalendarDaySummaryModel.fromEntity(entity.summary),
      timezone: entity.timezone,
      currentLocalDate: entity.currentLocalDate,
      tasks: entity.tasks.map(TaskModel.fromEntity).toList(),
      manualCompletionAt: entity.manualCompletionAt,
    );
  }

  CalendarDayDetailEntity toEntity() {
    return CalendarDayDetailEntity(
      summary: summary.toEntity(),
      timezone: timezone,
      currentLocalDate: currentLocalDate,
      tasks: List<TaskEntity>.unmodifiable(
        tasks.map((TaskModel t) => t.toEntity()),
      ),
      manualCompletionAt: manualCompletionAt,
    );
  }

  CalendarDayDetailModel copyWith({
    CalendarDaySummaryModel? summary,
    String? timezone,
    DateTime? currentLocalDate,
    List<TaskModel>? tasks,
    Object? manualCompletionAt = _sentinel,
  }) {
    return CalendarDayDetailModel(
      summary: summary ?? this.summary,
      timezone: timezone ?? this.timezone,
      currentLocalDate: currentLocalDate ?? this.currentLocalDate,
      tasks: tasks ?? this.tasks,
      manualCompletionAt: identical(manualCompletionAt, _sentinel)
          ? this.manualCompletionAt
          : manualCompletionAt as DateTime?,
    );
  }
}
