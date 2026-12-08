import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';

enum InsightPeriod { daily, weekly, monthly }

class InsightData extends Equatable {
  final ProductivityOverviewEntity overview;
  final WeeklyProductivityEntity weekly;
  final StreakSummaryEntity streaks;
  final List<HeatmapDayEntity> heatmap;
  final InsightPeriod selectedPeriod;
  final DateTime? selectedDate;

  const InsightData({
    required this.overview,
    required this.weekly,
    required this.streaks,
    required this.heatmap,
    this.selectedPeriod = InsightPeriod.weekly,
    this.selectedDate,
  });

  bool get isEmptyHistory =>
      overview.hasNoTasks && weekly.eligibleTasks == 0 && heatmap.isEmpty;

  InsightData copyWith({
    ProductivityOverviewEntity? overview,
    WeeklyProductivityEntity? weekly,
    StreakSummaryEntity? streaks,
    List<HeatmapDayEntity>? heatmap,
    InsightPeriod? selectedPeriod,
    DateTime? selectedDate,
  }) {
    return InsightData(
      overview: overview ?? this.overview,
      weekly: weekly ?? this.weekly,
      streaks: streaks ?? this.streaks,
      heatmap: heatmap ?? this.heatmap,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      selectedDate: selectedDate ?? this.selectedDate,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    overview,
    weekly,
    streaks,
    heatmap,
    selectedPeriod,
    selectedDate,
  ];
}

sealed class InsightState extends Equatable {
  const InsightState();

  InsightData? get currentData => switch (this) {
    InsightInitial() => null,
    InsightLoading(:final InsightData? data) => data,
    InsightLoaded(:final InsightData data) => data,
    InsightRefreshing(:final InsightData data) => data,
    InsightError(:final InsightData? data) => data,
  };

  @override
  List<Object?> get props => <Object?>[];
}

class InsightInitial extends InsightState {
  const InsightInitial();
}

class InsightLoading extends InsightState {
  final InsightData? data;

  const InsightLoading({this.data});

  @override
  List<Object?> get props => <Object?>[data];
}

class InsightLoaded extends InsightState {
  final InsightData data;

  const InsightLoaded({required this.data});

  @override
  List<Object?> get props => <Object?>[data];
}

class InsightRefreshing extends InsightState {
  final InsightData data;

  const InsightRefreshing({required this.data});

  @override
  List<Object?> get props => <Object?>[data];
}

class InsightError extends InsightState {
  final AppFailure failure;
  final InsightData? data;

  const InsightError({required this.failure, this.data});

  @override
  List<Object?> get props => <Object?>[failure, data];
}
