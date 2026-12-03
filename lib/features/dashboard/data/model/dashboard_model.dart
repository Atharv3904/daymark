import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';

class DashboardUserSummaryModel {
  final String? fullName;
  final String? profilePhotoUrl;
  final String timezone;

  const DashboardUserSummaryModel({
    this.fullName,
    this.profilePhotoUrl,
    required this.timezone,
  });

  factory DashboardUserSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardUserSummaryModel(
      fullName: json['full_name'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
    );
  }

  DashboardUserSummaryEntity toEntity() {
    return DashboardUserSummaryEntity(
      fullName: fullName,
      profilePhotoUrl: profilePhotoUrl,
      timezone: timezone,
    );
  }
}

class DashboardDailySummaryModel {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int completionPercentage;

  const DashboardDailySummaryModel({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.completionPercentage,
  });

  factory DashboardDailySummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardDailySummaryModel(
      totalTasks: (json['total_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      pendingTasks: (json['pending_tasks'] as num?)?.toInt() ?? 0,
      overdueTasks: (json['overdue_tasks'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completion_percentage'] as num?)?.toInt() ?? 0,
    );
  }

  DashboardDailySummaryEntity toEntity() {
    return DashboardDailySummaryEntity(
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      pendingTasks: pendingTasks,
      overdueTasks: overdueTasks,
      completionPercentage: completionPercentage,
    );
  }
}

class DashboardWeeklyDayModel {
  final DateTime date;
  final String dayLabel;
  final int eligibleTasks;
  final int completedTasks;
  final int? completionPercentage;
  final bool isProductive;

  const DashboardWeeklyDayModel({
    required this.date,
    required this.dayLabel,
    required this.eligibleTasks,
    required this.completedTasks,
    this.completionPercentage,
    required this.isProductive,
  });

  factory DashboardWeeklyDayModel.fromJson(Map<String, dynamic> json) {
    return DashboardWeeklyDayModel(
      date: DateTime.parse(json['date'] as String),
      dayLabel: (json['day_label'] as String?) ?? '',
      eligibleTasks: (json['eligible_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      completionPercentage: (json['completion_percentage'] as num?)?.toInt(),
      isProductive: (json['is_productive'] as bool?) ?? false,
    );
  }

  DashboardWeeklyDayEntity toEntity() {
    return DashboardWeeklyDayEntity(
      date: date,
      dayLabel: dayLabel,
      eligibleTasks: eligibleTasks,
      completedTasks: completedTasks,
      completionPercentage: completionPercentage,
      isProductive: isProductive,
    );
  }
}

class DashboardWeeklySummaryModel {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int eligibleTasks;
  final int completedTasks;
  final int completionPercentage;
  final int? previousWeekPercentage;
  final int? deltaPercentage;
  final List<DashboardWeeklyDayModel> days;

  const DashboardWeeklySummaryModel({
    required this.weekStart,
    required this.weekEnd,
    required this.eligibleTasks,
    required this.completedTasks,
    required this.completionPercentage,
    this.previousWeekPercentage,
    this.deltaPercentage,
    required this.days,
  });

  factory DashboardWeeklySummaryModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawDays =
        (json['days'] as List<dynamic>?) ?? <dynamic>[];
    return DashboardWeeklySummaryModel(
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
          .map(DashboardWeeklyDayModel.fromJson)
          .toList(),
    );
  }

  DashboardWeeklySummaryEntity toEntity() {
    return DashboardWeeklySummaryEntity(
      weekStart: weekStart,
      weekEnd: weekEnd,
      eligibleTasks: eligibleTasks,
      completedTasks: completedTasks,
      completionPercentage: completionPercentage,
      previousWeekPercentage: previousWeekPercentage,
      deltaPercentage: deltaPercentage,
      days: days.map((DashboardWeeklyDayModel d) => d.toEntity()).toList(),
    );
  }
}

class DashboardStreakModel {
  final int currentStreak;
  final int longestStreak;
  final int totalProductiveDays;

  const DashboardStreakModel({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalProductiveDays,
  });

  factory DashboardStreakModel.fromJson(Map<String, dynamic> json) {
    return DashboardStreakModel(
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      totalProductiveDays:
          (json['total_productive_days'] as num?)?.toInt() ?? 0,
    );
  }

  DashboardStreakEntity toEntity() {
    return DashboardStreakEntity(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalProductiveDays: totalProductiveDays,
    );
  }
}

class DashboardUpcomingTaskModel {
  final String id;
  final String title;
  final DateTime dueDate;
  final String? startTime;
  final String? endTime;
  final String priority;
  final String status;
  final String? categoryName;

  const DashboardUpcomingTaskModel({
    required this.id,
    required this.title,
    required this.dueDate,
    this.startTime,
    this.endTime,
    required this.priority,
    required this.status,
    this.categoryName,
  });

  factory DashboardUpcomingTaskModel.fromJson(Map<String, dynamic> json) {
    return DashboardUpcomingTaskModel(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      dueDate: DateTime.parse(json['due_date'] as String),
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      priority: (json['priority'] as String?) ?? 'medium',
      status: (json['status'] as String?) ?? 'pending',
      categoryName: json['category_name'] as String?,
    );
  }

  DashboardUpcomingTaskEntity toEntity() {
    return DashboardUpcomingTaskEntity(
      id: id,
      title: title,
      dueDate: dueDate,
      startTime: startTime,
      endTime: endTime,
      priority: priority,
      status: status,
      categoryName: categoryName,
    );
  }
}

class DashboardModel {
  final DateTime selectedDate;
  final DateTime currentLocalDate;
  final String timezone;
  final DashboardUserSummaryModel user;
  final DashboardDailySummaryModel dailySummary;
  final DashboardWeeklySummaryModel weeklySummary;
  final DashboardStreakModel streaks;
  final List<DashboardUpcomingTaskModel> upcomingTasks;

  const DashboardModel({
    required this.selectedDate,
    required this.currentLocalDate,
    required this.timezone,
    required this.user,
    required this.dailySummary,
    required this.weeklySummary,
    required this.streaks,
    required this.upcomingTasks,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTasks =
        (json['upcoming_tasks'] as List<dynamic>?) ?? <dynamic>[];
    return DashboardModel(
      selectedDate: DateTime.parse(json['selected_date'] as String),
      currentLocalDate: DateTime.parse(json['current_local_date'] as String),
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      user: DashboardUserSummaryModel.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      dailySummary: DashboardDailySummaryModel.fromJson(
        (json['daily_summary'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      weeklySummary: DashboardWeeklySummaryModel.fromJson(
        (json['weekly_summary'] as Map<String, dynamic>?) ??
            <String, dynamic>{},
      ),
      streaks: DashboardStreakModel.fromJson(
        (json['streaks'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      upcomingTasks: rawTasks
          .whereType<Map<String, dynamic>>()
          .map(DashboardUpcomingTaskModel.fromJson)
          .toList(),
    );
  }

  DashboardEntity toEntity() {
    return DashboardEntity(
      selectedDate: selectedDate,
      currentLocalDate: currentLocalDate,
      timezone: timezone,
      user: user.toEntity(),
      dailySummary: dailySummary.toEntity(),
      weeklySummary: weeklySummary.toEntity(),
      streaks: streaks.toEntity(),
      upcomingTasks: upcomingTasks
          .map((DashboardUpcomingTaskModel t) => t.toEntity())
          .toList(),
    );
  }
}
