import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';

class StreakSummaryModel {
  final int currentStreak;
  final int longestStreak;
  final int totalProductiveDays;

  const StreakSummaryModel({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalProductiveDays,
  });

  factory StreakSummaryModel.fromJson(Map<String, dynamic> json) {
    return StreakSummaryModel(
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      totalProductiveDays:
          (json['total_productive_days'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'total_productive_days': totalProductiveDays,
    };
  }

  factory StreakSummaryModel.fromEntity(StreakSummaryEntity entity) {
    return StreakSummaryModel(
      currentStreak: entity.currentStreak,
      longestStreak: entity.longestStreak,
      totalProductiveDays: entity.totalProductiveDays,
    );
  }

  StreakSummaryEntity toEntity() {
    return StreakSummaryEntity(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalProductiveDays: totalProductiveDays,
    );
  }

  StreakSummaryModel copyWith({
    int? currentStreak,
    int? longestStreak,
    int? totalProductiveDays,
  }) {
    return StreakSummaryModel(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalProductiveDays: totalProductiveDays ?? this.totalProductiveDays,
    );
  }
}
