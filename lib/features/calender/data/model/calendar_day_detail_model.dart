import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/task/data/model/task_model.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

const Object _sentinel = Object();

class CalendarSectionErrorModel {
  final String code;
  final String message;

  const CalendarSectionErrorModel({required this.code, required this.message});

  factory CalendarSectionErrorModel.fromJson(Map<String, dynamic> json) {
    return CalendarSectionErrorModel(
      code: (json['code'] as String?) ?? 'UNKNOWN_ERROR',
      message:
          (json['message'] as String?) ??
          'Unable to load this section right now.',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'code': code, 'message': message};
  }

  factory CalendarSectionErrorModel.fromEntity(
    CalendarSectionErrorEntity entity,
  ) {
    return CalendarSectionErrorModel(
      code: entity.code,
      message: entity.message,
    );
  }

  CalendarSectionErrorEntity toEntity() {
    return CalendarSectionErrorEntity(code: code, message: message);
  }
}

class CalendarDayDetailModel {
  final CalendarDaySummaryModel? summary;
  final String timezone;
  final DateTime currentLocalDate;
  final List<TaskModel> tasks;
  final DateTime? manualCompletionAt;
  final CalendarSectionErrorModel? historyError;
  final CalendarSectionErrorModel? tasksError;

  const CalendarDayDetailModel({
    required this.summary,
    required this.timezone,
    required this.currentLocalDate,
    required this.tasks,
    this.manualCompletionAt,
    this.historyError,
    this.tasksError,
  });

  factory CalendarDayDetailModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTasks =
        (json['tasks'] as List<dynamic>?) ?? <dynamic>[];
    final String? rawManualAt = json['manual_completion_at'] as String?;
    final dynamic rawSummary = json['summary'];
    final dynamic rawHistoryError = json['history_error'];
    final dynamic rawTasksError = json['tasks_error'];

    return CalendarDayDetailModel(
      summary: rawSummary is Map<String, dynamic>
          ? CalendarDaySummaryModel.fromJson(rawSummary)
          : null,
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      currentLocalDate: DateTime.parse(json['current_local_date'] as String),
      tasks: rawTasks
          .whereType<Map<String, dynamic>>()
          .map(TaskModel.fromJson)
          .toList(),
      manualCompletionAt: rawManualAt != null
          ? DateTime.parse(rawManualAt)
          : null,
      historyError: rawHistoryError is Map<String, dynamic>
          ? CalendarSectionErrorModel.fromJson(rawHistoryError)
          : null,
      tasksError: rawTasksError is Map<String, dynamic>
          ? CalendarSectionErrorModel.fromJson(rawTasksError)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'summary': summary?.toJson(),
      'timezone': timezone,
      'current_local_date': formatCalendarDateOnly(currentLocalDate),
      'tasks': tasks.map((TaskModel t) => t.toJson()).toList(),
      'manual_completion_at': manualCompletionAt?.toIso8601String(),
      'history_error': historyError?.toJson(),
      'tasks_error': tasksError?.toJson(),
    };
  }

  factory CalendarDayDetailModel.fromEntity(CalendarDayDetailEntity entity) {
    return CalendarDayDetailModel(
      summary: entity.summary != null
          ? CalendarDaySummaryModel.fromEntity(entity.summary!)
          : null,
      timezone: entity.timezone,
      currentLocalDate: entity.currentLocalDate,
      tasks: entity.tasks.map(TaskModel.fromEntity).toList(),
      manualCompletionAt: entity.manualCompletionAt,
      historyError: entity.historyError != null
          ? CalendarSectionErrorModel.fromEntity(entity.historyError!)
          : null,
      tasksError: entity.tasksError != null
          ? CalendarSectionErrorModel.fromEntity(entity.tasksError!)
          : null,
    );
  }

  CalendarDayDetailEntity toEntity() {
    return CalendarDayDetailEntity(
      summary: summary?.toEntity(),
      timezone: timezone,
      currentLocalDate: currentLocalDate,
      tasks: List<TaskEntity>.unmodifiable(
        tasks.map((TaskModel t) => t.toEntity()),
      ),
      manualCompletionAt: manualCompletionAt,
      historyError: historyError?.toEntity(),
      tasksError: tasksError?.toEntity(),
    );
  }

  CalendarDayDetailModel copyWith({
    Object? summary = _sentinel,
    String? timezone,
    DateTime? currentLocalDate,
    List<TaskModel>? tasks,
    Object? manualCompletionAt = _sentinel,
    Object? historyError = _sentinel,
    Object? tasksError = _sentinel,
  }) {
    return CalendarDayDetailModel(
      summary: identical(summary, _sentinel)
          ? this.summary
          : summary as CalendarDaySummaryModel?,
      timezone: timezone ?? this.timezone,
      currentLocalDate: currentLocalDate ?? this.currentLocalDate,
      tasks: tasks ?? this.tasks,
      manualCompletionAt: identical(manualCompletionAt, _sentinel)
          ? this.manualCompletionAt
          : manualCompletionAt as DateTime?,
      historyError: identical(historyError, _sentinel)
          ? this.historyError
          : historyError as CalendarSectionErrorModel?,
      tasksError: identical(tasksError, _sentinel)
          ? this.tasksError
          : tasksError as CalendarSectionErrorModel?,
    );
  }
}
