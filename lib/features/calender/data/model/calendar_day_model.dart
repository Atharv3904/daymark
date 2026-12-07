import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';

const Object _sentinel = Object();

String formatCalendarDateOnly(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class CalendarDaySummaryModel {
  final DateTime date;
  final CalendarDayState status;
  final int? completionPercentage;
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final bool isManuallyCompleted;
  final CalendarCompletionSource completionSource;
  final bool isCurrentDay;

  const CalendarDaySummaryModel({
    required this.date,
    required this.status,
    this.completionPercentage,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.isManuallyCompleted,
    required this.completionSource,
    required this.isCurrentDay,
  });

  factory CalendarDaySummaryModel.fromJson(Map<String, dynamic> json) {
    return CalendarDaySummaryModel(
      date: DateTime.parse(json['date'] as String),
      status: CalendarDayState.fromApiValue(
        (json['status'] as String?) ?? 'no_scheduled_tasks',
      ),
      completionPercentage: (json['completion_percentage'] as num?)?.toInt(),
      totalTasks: (json['total_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      pendingTasks: (json['pending_tasks'] as num?)?.toInt() ?? 0,
      overdueTasks: (json['overdue_tasks'] as num?)?.toInt() ?? 0,
      isManuallyCompleted: (json['is_manually_completed'] as bool?) ?? false,
      completionSource: CalendarCompletionSource.fromApiValue(
        (json['completion_source'] as String?) ?? 'none',
      ),
      isCurrentDay: (json['is_current_day'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': formatCalendarDateOnly(date),
      'status': status.apiValue,
      'completion_percentage': completionPercentage,
      'total_tasks': totalTasks,
      'completed_tasks': completedTasks,
      'pending_tasks': pendingTasks,
      'overdue_tasks': overdueTasks,
      'is_manually_completed': isManuallyCompleted,
      'completion_source': completionSource.apiValue,
      'is_current_day': isCurrentDay,
    };
  }

  factory CalendarDaySummaryModel.fromEntity(CalendarDaySummaryEntity entity) {
    return CalendarDaySummaryModel(
      date: entity.date,
      status: entity.status,
      completionPercentage: entity.completionPercentage,
      totalTasks: entity.totalTasks,
      completedTasks: entity.completedTasks,
      pendingTasks: entity.pendingTasks,
      overdueTasks: entity.overdueTasks,
      isManuallyCompleted: entity.isManuallyCompleted,
      completionSource: entity.completionSource,
      isCurrentDay: entity.isCurrentDay,
    );
  }

  CalendarDaySummaryEntity toEntity() {
    return CalendarDaySummaryEntity(
      date: date,
      status: status,
      completionPercentage: completionPercentage,
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      pendingTasks: pendingTasks,
      overdueTasks: overdueTasks,
      isManuallyCompleted: isManuallyCompleted,
      completionSource: completionSource,
      isCurrentDay: isCurrentDay,
    );
  }

  CalendarDaySummaryModel copyWith({
    DateTime? date,
    CalendarDayState? status,
    Object? completionPercentage = _sentinel,
    int? totalTasks,
    int? completedTasks,
    int? pendingTasks,
    int? overdueTasks,
    bool? isManuallyCompleted,
    CalendarCompletionSource? completionSource,
    bool? isCurrentDay,
  }) {
    return CalendarDaySummaryModel(
      date: date ?? this.date,
      status: status ?? this.status,
      completionPercentage: identical(completionPercentage, _sentinel)
          ? this.completionPercentage
          : completionPercentage as int?,
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      pendingTasks: pendingTasks ?? this.pendingTasks,
      overdueTasks: overdueTasks ?? this.overdueTasks,
      isManuallyCompleted: isManuallyCompleted ?? this.isManuallyCompleted,
      completionSource: completionSource ?? this.completionSource,
      isCurrentDay: isCurrentDay ?? this.isCurrentDay,
    );
  }
}
