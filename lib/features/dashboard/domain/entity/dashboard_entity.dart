import 'package:equatable/equatable.dart';

class DashboardUserSummaryEntity extends Equatable {
  final String? fullName;
  final String? profilePhotoUrl;
  final String timezone;

  const DashboardUserSummaryEntity({
    this.fullName,
    this.profilePhotoUrl,
    required this.timezone,
  });

  String get displayName {
    final String? trimmed = fullName?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }
    return 'there';
  }

  @override
  List<Object?> get props => <Object?>[fullName, profilePhotoUrl, timezone];
}

class DashboardDailySummaryEntity extends Equatable {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int completionPercentage;

  const DashboardDailySummaryEntity({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.completionPercentage,
  });

  @override
  List<Object?> get props => <Object?>[
    totalTasks,
    completedTasks,
    pendingTasks,
    overdueTasks,
    completionPercentage,
  ];
}

class DashboardWeeklyDayEntity extends Equatable {
  final DateTime date;
  final String dayLabel;
  final int eligibleTasks;
  final int completedTasks;
  final int? completionPercentage;
  final bool isProductive;

  const DashboardWeeklyDayEntity({
    required this.date,
    required this.dayLabel,
    required this.eligibleTasks,
    required this.completedTasks,
    this.completionPercentage,
    required this.isProductive,
  });

  @override
  List<Object?> get props => <Object?>[
    date,
    dayLabel,
    eligibleTasks,
    completedTasks,
    completionPercentage,
    isProductive,
  ];
}

class DashboardWeeklySummaryEntity extends Equatable {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int eligibleTasks;
  final int completedTasks;
  final int completionPercentage;
  final int? previousWeekPercentage;
  final int? deltaPercentage;
  final List<DashboardWeeklyDayEntity> days;

  const DashboardWeeklySummaryEntity({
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

class DashboardStreakEntity extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final int totalProductiveDays;

  const DashboardStreakEntity({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalProductiveDays,
  });

  @override
  List<Object?> get props => <Object?>[
    currentStreak,
    longestStreak,
    totalProductiveDays,
  ];
}

class DashboardUpcomingTaskEntity extends Equatable {
  final String id;
  final String title;
  final DateTime dueDate;
  final String? startTime;
  final String? endTime;
  final String priority;
  final String status;
  final String? categoryName;

  const DashboardUpcomingTaskEntity({
    required this.id,
    required this.title,
    required this.dueDate,
    this.startTime,
    this.endTime,
    required this.priority,
    required this.status,
    this.categoryName,
  });

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    dueDate,
    startTime,
    endTime,
    priority,
    status,
    categoryName,
  ];
}

class DashboardEntity extends Equatable {
  final DateTime selectedDate;
  final DateTime currentLocalDate;
  final String timezone;
  final DashboardUserSummaryEntity user;
  final DashboardDailySummaryEntity dailySummary;
  final DashboardWeeklySummaryEntity weeklySummary;
  final DashboardStreakEntity streaks;
  final List<DashboardUpcomingTaskEntity> upcomingTasks;

  const DashboardEntity({
    required this.selectedDate,
    required this.currentLocalDate,
    required this.timezone,
    required this.user,
    required this.dailySummary,
    required this.weeklySummary,
    required this.streaks,
    required this.upcomingTasks,
  });

  bool get hasNoTasks =>
      dailySummary.totalTasks == 0 &&
      dailySummary.overdueTasks == 0 &&
      upcomingTasks.isEmpty;

  @override
  List<Object?> get props => <Object?>[
    selectedDate,
    currentLocalDate,
    timezone,
    user,
    dailySummary,
    weeklySummary,
    streaks,
    upcomingTasks,
  ];
}
