import 'package:daymark_tracking/features/insight/data/model/daily_productivity_point_model.dart';
import 'package:daymark_tracking/features/insight/data/model/streak_summary_model.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';

class ProductivityOverviewModel {
  final DateTime date;
  final String timezone;
  final int dailyEligibleTasks;
  final int dailyCompletedTasks;
  final int dailyCompletionPercentage;
  final int weeklyScore;
  final int monthlyScore;
  final StreakSummaryModel streaks;

  const ProductivityOverviewModel({
    required this.date,
    required this.timezone,
    required this.dailyEligibleTasks,
    required this.dailyCompletedTasks,
    required this.dailyCompletionPercentage,
    required this.weeklyScore,
    required this.monthlyScore,
    required this.streaks,
  });

  factory ProductivityOverviewModel.fromJson(Map<String, dynamic> json) {
    return ProductivityOverviewModel(
      date: DateTime.parse(json['date'] as String),
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      dailyEligibleTasks: (json['daily_eligible_tasks'] as num?)?.toInt() ?? 0,
      dailyCompletedTasks:
          (json['daily_completed_tasks'] as num?)?.toInt() ?? 0,
      dailyCompletionPercentage:
          (json['daily_completion_percentage'] as num?)?.toInt() ?? 0,
      weeklyScore: (json['weekly_score'] as num?)?.toInt() ?? 0,
      monthlyScore: (json['monthly_score'] as num?)?.toInt() ?? 0,
      streaks: StreakSummaryModel.fromJson(
        (json['streaks'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': formatInsightDateOnly(date),
      'timezone': timezone,
      'daily_eligible_tasks': dailyEligibleTasks,
      'daily_completed_tasks': dailyCompletedTasks,
      'daily_completion_percentage': dailyCompletionPercentage,
      'weekly_score': weeklyScore,
      'monthly_score': monthlyScore,
      'streaks': streaks.toJson(),
    };
  }

  factory ProductivityOverviewModel.fromEntity(
    ProductivityOverviewEntity entity,
  ) {
    return ProductivityOverviewModel(
      date: entity.date,
      timezone: entity.timezone,
      dailyEligibleTasks: entity.dailyEligibleTasks,
      dailyCompletedTasks: entity.dailyCompletedTasks,
      dailyCompletionPercentage: entity.dailyCompletionPercentage,
      weeklyScore: entity.weeklyScore,
      monthlyScore: entity.monthlyScore,
      streaks: StreakSummaryModel.fromEntity(entity.streaks),
    );
  }

  ProductivityOverviewEntity toEntity() {
    return ProductivityOverviewEntity(
      date: date,
      timezone: timezone,
      dailyEligibleTasks: dailyEligibleTasks,
      dailyCompletedTasks: dailyCompletedTasks,
      dailyCompletionPercentage: dailyCompletionPercentage,
      weeklyScore: weeklyScore,
      monthlyScore: monthlyScore,
      streaks: streaks.toEntity(),
    );
  }

  ProductivityOverviewModel copyWith({
    DateTime? date,
    String? timezone,
    int? dailyEligibleTasks,
    int? dailyCompletedTasks,
    int? dailyCompletionPercentage,
    int? weeklyScore,
    int? monthlyScore,
    StreakSummaryModel? streaks,
  }) {
    return ProductivityOverviewModel(
      date: date ?? this.date,
      timezone: timezone ?? this.timezone,
      dailyEligibleTasks: dailyEligibleTasks ?? this.dailyEligibleTasks,
      dailyCompletedTasks: dailyCompletedTasks ?? this.dailyCompletedTasks,
      dailyCompletionPercentage:
          dailyCompletionPercentage ?? this.dailyCompletionPercentage,
      weeklyScore: weeklyScore ?? this.weeklyScore,
      monthlyScore: monthlyScore ?? this.monthlyScore,
      streaks: streaks ?? this.streaks,
    );
  }
}
