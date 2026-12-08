import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/features/insight/domain/entity/daily_productivity_point_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_heatmap_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_overview_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_streaks_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_weekly_productivity_usecase.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_cubit.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_state.dart';

class _FakeInsightRepository implements InsightRepository {
  AppFailure? nextFailure;
  bool emptyHistory = false;
  DateTime? lastOverviewDate;
  DateTime? lastWeeklyDate;

  @override
  Future<Either<AppFailure, ProductivityOverviewEntity>> getOverview(
    GetProductivityOverviewParams params,
  ) async {
    lastOverviewDate = params.date;
    if (nextFailure != null) {
      return Left<AppFailure, ProductivityOverviewEntity>(nextFailure!);
    }
    final DateTime d = params.date ?? DateTime(2026, 12, 8);
    return Right<AppFailure, ProductivityOverviewEntity>(
      ProductivityOverviewEntity(
        date: d,
        timezone: 'Asia/Kolkata',
        dailyEligibleTasks: emptyHistory ? 0 : 5,
        dailyCompletedTasks: emptyHistory ? 0 : 4,
        dailyCompletionPercentage: emptyHistory ? 0 : 80,
        weeklyScore: emptyHistory ? 0 : 82,
        monthlyScore: emptyHistory ? 0 : 78,
        streaks: StreakSummaryEntity(
          currentStreak: emptyHistory ? 0 : 3,
          longestStreak: emptyHistory ? 0 : 8,
          totalProductiveDays: emptyHistory ? 0 : 14,
        ),
      ),
    );
  }

  @override
  Future<Either<AppFailure, WeeklyProductivityEntity>> getWeekly(
    GetWeeklyProductivityParams params,
  ) async {
    lastWeeklyDate = params.date;
    if (nextFailure != null) {
      return Left<AppFailure, WeeklyProductivityEntity>(nextFailure!);
    }
    return Right<AppFailure, WeeklyProductivityEntity>(
      WeeklyProductivityEntity(
        weekStart: DateTime(2026, 12, 7),
        weekEnd: DateTime(2026, 12, 13),
        eligibleTasks: emptyHistory ? 0 : 10,
        completedTasks: emptyHistory ? 0 : 8,
        completionPercentage: emptyHistory ? 0 : 80,
        previousWeekPercentage: emptyHistory ? null : 70,
        deltaPercentage: emptyHistory ? null : 10,
        days: emptyHistory
            ? const <DailyProductivityPointEntity>[]
            : <DailyProductivityPointEntity>[
                DailyProductivityPointEntity(
                  date: DateTime(2026, 12, 7),
                  dayLabel: 'Mon',
                  eligibleTasks: 5,
                  completedTasks: 4,
                  completionPercentage: 80,
                  isProductive: true,
                ),
              ],
      ),
    );
  }

  @override
  Future<Either<AppFailure, StreakSummaryEntity>> getStreaks() async {
    if (nextFailure != null) {
      return Left<AppFailure, StreakSummaryEntity>(nextFailure!);
    }
    return Right<AppFailure, StreakSummaryEntity>(
      StreakSummaryEntity(
        currentStreak: emptyHistory ? 0 : 3,
        longestStreak: emptyHistory ? 0 : 8,
        totalProductiveDays: emptyHistory ? 0 : 14,
      ),
    );
  }

  @override
  Future<Either<AppFailure, List<HeatmapDayEntity>>> getHeatmap(
    GetProductivityHeatmapParams params,
  ) async {
    if (nextFailure != null) {
      return Left<AppFailure, List<HeatmapDayEntity>>(nextFailure!);
    }
    if (emptyHistory) {
      return const Right<AppFailure, List<HeatmapDayEntity>>(
        <HeatmapDayEntity>[],
      );
    }
    return Right<AppFailure, List<HeatmapDayEntity>>(<HeatmapDayEntity>[
      HeatmapDayEntity(
        date: DateTime(2026, 12, 8),
        eligibleTasks: 5,
        completedTasks: 4,
        completionPercentage: 80,
        isProductive: true,
      ),
    ]);
  }
}

void main() {
  late _FakeInsightRepository repository;
  late InsightCubit cubit;

  setUp(() {
    repository = _FakeInsightRepository();
    cubit = InsightCubit(
      GetProductivityOverviewUseCase(repository),
      GetWeeklyProductivityUseCase(repository),
      GetProductivityStreaksUseCase(repository),
      GetProductivityHeatmapUseCase(repository),
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  test(
    'loadInsights emits Loading then Loaded and supports empty history',
    () async {
      expect(cubit.state, const InsightInitial());

      final List<InsightState> states = <InsightState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.loadInsights();
      await Future<void>.delayed(Duration.zero);

      expect(states.length, 2);
      expect(states[0], const InsightLoading());
      expect(states[1], isA<InsightLoaded>());
      final InsightLoaded loaded = states[1] as InsightLoaded;
      expect(loaded.data.overview.weeklyScore, 82);
      expect(loaded.data.isEmptyHistory, isFalse);

      repository.emptyHistory = true;
      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(states.length, 4);
      expect(states[2], isA<InsightRefreshing>());
      final InsightLoaded emptyLoaded = states[3] as InsightLoaded;
      expect(emptyLoaded.data.isEmptyHistory, isTrue);

      await sub.cancel();
    },
  );

  test(
    'selectPeriod, selectDate, error preservation, and reset work cleanly',
    () async {
      await cubit.loadInsights();
      cubit.selectPeriod(InsightPeriod.monthly);
      expect(
        (cubit.state as InsightLoaded).data.selectedPeriod,
        InsightPeriod.monthly,
      );

      final DateTime targetDate = DateTime(2026, 12, 1);
      await cubit.selectDate(targetDate);
      expect(repository.lastOverviewDate, targetDate);
      expect(repository.lastWeeklyDate, targetDate);

      // Error during refresh preserves previous data
      repository.nextFailure = const NetworkFailure();
      await cubit.refresh();
      expect(cubit.state, isA<InsightError>());
      final InsightError errorState = cubit.state as InsightError;
      expect(errorState.failure, isA<NetworkFailure>());
      expect(errorState.data, isNotNull);

      // Reset clears everything back to InsightInitial
      cubit.reset();
      expect(cubit.state, const InsightInitial());

      // Cold-start error has null data
      await cubit.loadInsights();
      expect(cubit.state, isA<InsightError>());
      expect((cubit.state as InsightError).data, isNull);
    },
  );

  test('GetIt resolves InsightCubit and its dependencies', () async {
    await getIt.reset();
    setupInjection();

    final InsightCubit resolved = getIt<InsightCubit>();
    expect(resolved.state, const InsightInitial());
    await resolved.close();
    await getIt.reset();
  });
}
