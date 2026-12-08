import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_heatmap_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_overview_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_streaks_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_weekly_productivity_usecase.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_state.dart';

class InsightCubit extends Cubit<InsightState> {
  final GetProductivityOverviewUseCase _getOverviewUseCase;
  final GetWeeklyProductivityUseCase _getWeeklyUseCase;
  final GetProductivityStreaksUseCase _getStreaksUseCase;
  final GetProductivityHeatmapUseCase _getHeatmapUseCase;

  DateTime? _selectedDate;
  DateTime? _heatmapStartDate;
  DateTime? _heatmapEndDate;
  InsightPeriod _selectedPeriod = InsightPeriod.weekly;

  InsightCubit(
    this._getOverviewUseCase,
    this._getWeeklyUseCase,
    this._getStreaksUseCase,
    this._getHeatmapUseCase,
  ) : super(const InsightInitial());

  Future<void> loadInsights({
    DateTime? date,
    DateTime? heatmapStartDate,
    DateTime? heatmapEndDate,
  }) async {
    if (state is InsightLoading || state is InsightRefreshing) {
      return;
    }

    _selectedDate = date ?? _selectedDate;
    _heatmapStartDate = heatmapStartDate ?? _heatmapStartDate;
    _heatmapEndDate = heatmapEndDate ?? _heatmapEndDate;

    final InsightData? previous = state.currentData;
    if (previous != null) {
      emit(InsightRefreshing(data: previous));
    } else {
      emit(const InsightLoading());
    }

    final Future<Either<AppFailure, ProductivityOverviewEntity>>
    overviewFuture = _getOverviewUseCase.execute(
      GetProductivityOverviewParams(date: _selectedDate),
    );
    final Future<Either<AppFailure, WeeklyProductivityEntity>> weeklyFuture =
        _getWeeklyUseCase.execute(
          GetWeeklyProductivityParams(date: _selectedDate),
        );
    final Future<Either<AppFailure, StreakSummaryEntity>> streaksFuture =
        _getStreaksUseCase.execute();
    final Future<Either<AppFailure, List<HeatmapDayEntity>>> heatmapFuture =
        _getHeatmapUseCase.execute(
          GetProductivityHeatmapParams(
            startDate: _heatmapStartDate,
            endDate: _heatmapEndDate,
          ),
        );

    final Either<AppFailure, ProductivityOverviewEntity> overviewResult =
        await overviewFuture;
    final Either<AppFailure, WeeklyProductivityEntity> weeklyResult =
        await weeklyFuture;
    final Either<AppFailure, StreakSummaryEntity> streaksResult =
        await streaksFuture;
    final Either<AppFailure, List<HeatmapDayEntity>> heatmapResult =
        await heatmapFuture;

    final AppFailure? failure =
        _extractFailure(overviewResult) ??
        _extractFailure(weeklyResult) ??
        _extractFailure(streaksResult) ??
        _extractFailure(heatmapResult);

    if (failure != null) {
      emit(InsightError(failure: failure, data: previous));
      return;
    }

    final ProductivityOverviewEntity overview = overviewResult.getOrElse(
      () => throw StateError('Unreachable overview failure'),
    );
    final WeeklyProductivityEntity weekly = weeklyResult.getOrElse(
      () => throw StateError('Unreachable weekly failure'),
    );
    final StreakSummaryEntity streaks = streaksResult.getOrElse(
      () => throw StateError('Unreachable streaks failure'),
    );
    final List<HeatmapDayEntity> heatmap = heatmapResult.getOrElse(
      () => throw StateError('Unreachable heatmap failure'),
    );

    emit(
      InsightLoaded(
        data: InsightData(
          overview: overview,
          weekly: weekly,
          streaks: streaks,
          heatmap: heatmap,
          selectedPeriod: _selectedPeriod,
          selectedDate: _selectedDate ?? overview.date,
        ),
      ),
    );
  }

  void selectPeriod(InsightPeriod period) {
    _selectedPeriod = period;
    final InsightData? current = state.currentData;
    if (current != null && state is InsightLoaded) {
      emit(InsightLoaded(data: current.copyWith(selectedPeriod: period)));
    }
  }

  Future<void> selectDate(DateTime date) {
    _selectedDate = date;
    return loadInsights(date: date);
  }

  Future<void> refresh() => loadInsights(date: _selectedDate);

  void reset() {
    _selectedDate = null;
    _heatmapStartDate = null;
    _heatmapEndDate = null;
    _selectedPeriod = InsightPeriod.weekly;
    emit(const InsightInitial());
  }

  AppFailure? _extractFailure<T>(Either<AppFailure, T> result) {
    return result.fold((AppFailure failure) => failure, (_) => null);
  }
}
