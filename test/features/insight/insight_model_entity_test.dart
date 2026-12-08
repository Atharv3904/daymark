import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/features/insight/data/model/daily_productivity_point_model.dart';
import 'package:daymark_tracking/features/insight/data/model/heatmap_day_model.dart';
import 'package:daymark_tracking/features/insight/data/model/productivity_overview_model.dart';
import 'package:daymark_tracking/features/insight/data/model/streak_summary_model.dart';
import 'package:daymark_tracking/features/insight/data/model/weekly_productivity_model.dart';
import 'package:daymark_tracking/features/insight/domain/entity/daily_productivity_point_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';

Map<String, dynamic> _sampleDailyPointJson({
  String date = '2026-12-07',
  String dayLabel = 'Mon',
  int eligibleTasks = 5,
  int completedTasks = 4,
  int? completionPercentage = 80,
  bool isProductive = true,
}) => <String, dynamic>{
  'date': date,
  'day_label': dayLabel,
  'eligible_tasks': eligibleTasks,
  'completed_tasks': completedTasks,
  'completion_percentage': completionPercentage,
  'is_productive': isProductive,
};

void main() {
  test('StreakSummaryModel round-trips JSON, Entity, and copyWith', () {
    final StreakSummaryModel model = StreakSummaryModel.fromJson(
      <String, dynamic>{
        'current_streak': 4,
        'longest_streak': 9,
        'total_productive_days': 21,
      },
    );
    final StreakSummaryEntity entity = model.toEntity();

    expect(entity.currentStreak, 4);
    expect(entity.longestStreak, 9);
    expect(entity.totalProductiveDays, 21);
    expect(model.toJson()['current_streak'], 4);
    expect(StreakSummaryModel.fromEntity(entity).toEntity(), equals(entity));

    final StreakSummaryModel updated = model.copyWith(currentStreak: 5);
    expect(updated.currentStreak, 5);
    expect(updated.longestStreak, 9);

    final StreakSummaryModel empty = StreakSummaryModel.fromJson(
      <String, dynamic>{},
    );
    expect(
      empty.toEntity(),
      const StreakSummaryEntity(
        currentStreak: 0,
        longestStreak: 0,
        totalProductiveDays: 0,
      ),
    );
  });

  test('DailyProductivityPointModel round-trips JSON, Entity, and nullable copyWith', () {
    final DailyProductivityPointModel model =
        DailyProductivityPointModel.fromJson(_sampleDailyPointJson());
    final DailyProductivityPointEntity entity = model.toEntity();

    expect(entity.dayLabel, 'Mon');
    expect(entity.completionPercentage, 80);
    expect(entity.isProductive, isTrue);
    expect(model.toJson()['date'], '2026-12-07');
    expect(
      DailyProductivityPointModel.fromEntity(entity).toEntity(),
      equals(entity),
    );

    final DailyProductivityPointModel cleared = model.copyWith(
      eligibleTasks: 0,
      completedTasks: 0,
      completionPercentage: null,
      isProductive: false,
    );
    expect(cleared.completionPercentage, isNull);
    expect(cleared.isProductive, isFalse);
    expect(formatInsightDateOnly(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('WeeklyProductivityModel handles days, nullable deltas, and empty collections', () {
    final WeeklyProductivityModel model = WeeklyProductivityModel.fromJson(
      <String, dynamic>{
        'week_start': '2026-12-07',
        'week_end': '2026-12-13',
        'eligible_tasks': 10,
        'completed_tasks': 8,
        'completion_percentage': 80,
        'previous_week_percentage': 70,
        'delta_percentage': 10,
        'days': <Map<String, dynamic>>[
          _sampleDailyPointJson(),
          _sampleDailyPointJson(
            date: '2026-12-08',
            dayLabel: 'Tue',
            eligibleTasks: 0,
            completedTasks: 0,
            completionPercentage: null,
            isProductive: false,
          ),
        ],
      },
    );
    final WeeklyProductivityEntity entity = model.toEntity();

    expect(entity.days.length, 2);
    expect(entity.days[1].completionPercentage, isNull);
    expect(entity.previousWeekPercentage, 70);
    expect(entity.deltaPercentage, 10);
    expect(
      WeeklyProductivityModel.fromEntity(entity).toJson()['week_start'],
      '2026-12-07',
    );
    expect(
      WeeklyProductivityModel.fromEntity(entity).toEntity(),
      equals(entity),
    );

    final WeeklyProductivityModel cleared = model.copyWith(
      previousWeekPercentage: null,
      deltaPercentage: null,
    );
    expect(cleared.previousWeekPercentage, isNull);
    expect(cleared.deltaPercentage, isNull);

    final WeeklyProductivityModel emptyDays = WeeklyProductivityModel.fromJson(
      <String, dynamic>{
        'week_start': '2026-12-07',
        'week_end': '2026-12-13',
        'days': null,
      },
    );
    expect(emptyDays.toEntity().days, isEmpty);
  });

  test('ProductivityOverviewModel round-trips JSON, nested streaks, and hasNoTasks', () {
    final ProductivityOverviewModel model = ProductivityOverviewModel.fromJson(
      <String, dynamic>{
        'date': '2026-12-08',
        'timezone': 'Asia/Kolkata',
        'daily_eligible_tasks': 6,
        'daily_completed_tasks': 5,
        'daily_completion_percentage': 83,
        'weekly_score': 80,
        'monthly_score': 78,
        'streaks': <String, dynamic>{
          'current_streak': 3,
          'longest_streak': 7,
          'total_productive_days': 14,
        },
      },
    );
    final ProductivityOverviewEntity entity = model.toEntity();

    expect(entity.timezone, 'Asia/Kolkata');
    expect(entity.weeklyScore, 80);
    expect(entity.monthlyScore, 78);
    expect(entity.streaks.currentStreak, 3);
    expect(entity.hasNoTasks, isFalse);
    expect(model.toJson()['date'], '2026-12-08');
    expect(
      ProductivityOverviewModel.fromEntity(entity).toEntity(),
      equals(entity),
    );

    final ProductivityOverviewModel emptyModel =
        ProductivityOverviewModel.fromJson(<String, dynamic>{
          'date': '2026-12-08',
        });
    expect(emptyModel.timezone, 'Asia/Kolkata');
    expect(emptyModel.toEntity().hasNoTasks, isTrue);
  });

  test('HeatmapDayModel round-trips JSON, Entity, and nullable copyWith', () {
    final HeatmapDayModel model = HeatmapDayModel.fromJson(<String, dynamic>{
      'date': '2026-12-08',
      'eligible_tasks': 4,
      'completed_tasks': 4,
      'completion_percentage': 100,
      'is_productive': true,
    });
    final HeatmapDayEntity entity = model.toEntity();

    expect(entity.eligibleTasks, 4);
    expect(entity.completionPercentage, 100);
    expect(entity.isProductive, isTrue);
    expect(model.toJson()['date'], '2026-12-08');
    expect(HeatmapDayModel.fromEntity(entity).toEntity(), equals(entity));

    final HeatmapDayModel cleared = model.copyWith(
      completionPercentage: null,
      isProductive: false,
    );
    expect(cleared.completionPercentage, isNull);
    expect(cleared.isProductive, isFalse);
  });
}
