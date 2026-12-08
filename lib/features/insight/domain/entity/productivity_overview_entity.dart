import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';

class ProductivityOverviewEntity extends Equatable {
  final DateTime date;
  final String timezone;
  final int dailyEligibleTasks;
  final int dailyCompletedTasks;
  final int dailyCompletionPercentage;
  final int weeklyScore;
  final int monthlyScore;
  final StreakSummaryEntity streaks;

  const ProductivityOverviewEntity({
    required this.date,
    required this.timezone,
    required this.dailyEligibleTasks,
    required this.dailyCompletedTasks,
    required this.dailyCompletionPercentage,
    required this.weeklyScore,
    required this.monthlyScore,
    required this.streaks,
  });

  bool get hasNoTasks =>
      dailyEligibleTasks == 0 && streaks.totalProductiveDays == 0;

  @override
  List<Object?> get props => <Object?>[
    date,
    timezone,
    dailyEligibleTasks,
    dailyCompletedTasks,
    dailyCompletionPercentage,
    weeklyScore,
    monthlyScore,
    streaks,
  ];
}
