import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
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
import 'package:daymark_tracking/features/insight/presentation/pages/insights_page.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_empty_view.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_error_view.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_loading_skeleton.dart';

class _FakeInsightRepository implements InsightRepository {
  AppFailure? nextFailure;
  bool emptyHistory = false;
  Completer<void>? overviewGate;
  DateTime? lastSelectedDate;

  @override
  Future<Either<AppFailure, ProductivityOverviewEntity>> getOverview(
    GetProductivityOverviewParams params,
  ) async {
    lastSelectedDate = params.date;
    if (overviewGate != null) {
      await overviewGate!.future;
    }
    if (nextFailure != null) {
      return Left<AppFailure, ProductivityOverviewEntity>(nextFailure!);
    }
    final DateTime date = params.date ?? DateTime(2026, 12, 8);
    return Right<AppFailure, ProductivityOverviewEntity>(
      ProductivityOverviewEntity(
        date: date,
        timezone: 'Asia/Kolkata',
        dailyEligibleTasks: emptyHistory ? 0 : 5,
        dailyCompletedTasks: emptyHistory ? 0 : 4,
        dailyCompletionPercentage: emptyHistory ? 0 : 80,
        weeklyScore: emptyHistory ? 0 : 85,
        monthlyScore: emptyHistory ? 0 : 72,
        streaks: StreakSummaryEntity(
          currentStreak: emptyHistory ? 0 : 4,
          longestStreak: emptyHistory ? 0 : 11,
          totalProductiveDays: emptyHistory ? 0 : 21,
        ),
      ),
    );
  }

  @override
  Future<Either<AppFailure, WeeklyProductivityEntity>> getWeekly(
    GetWeeklyProductivityParams params,
  ) async {
    if (nextFailure != null) {
      return Left<AppFailure, WeeklyProductivityEntity>(nextFailure!);
    }
    return Right<AppFailure, WeeklyProductivityEntity>(
      WeeklyProductivityEntity(
        weekStart: DateTime(2026, 12, 7),
        weekEnd: DateTime(2026, 12, 13),
        eligibleTasks: emptyHistory ? 0 : 10,
        completedTasks: emptyHistory ? 0 : 8,
        completionPercentage: emptyHistory ? 0 : 85,
        previousWeekPercentage: emptyHistory ? null : 75,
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
                DailyProductivityPointEntity(
                  date: DateTime(2026, 12, 8),
                  dayLabel: 'Tue',
                  eligibleTasks: 5,
                  completedTasks: 5,
                  completionPercentage: 100,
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
        currentStreak: emptyHistory ? 0 : 4,
        longestStreak: emptyHistory ? 0 : 11,
        totalProductiveDays: emptyHistory ? 0 : 21,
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
        date: DateTime(2026, 12, 7),
        eligibleTasks: 5,
        completedTasks: 4,
        completionPercentage: 80,
        isProductive: true,
      ),
      HeatmapDayEntity(
        date: DateTime(2026, 12, 8),
        eligibleTasks: 5,
        completedTasks: 5,
        completionPercentage: 100,
        isProductive: true,
      ),
    ]);
  }
}

void main() {
  late _FakeInsightRepository repository;
  late InsightCubit cubit;

  Widget buildTestApp() {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: BlocProvider<InsightCubit>.value(
        value: cubit,
        child: const InsightsPage(),
      ),
    );
  }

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

  testWidgets('renders loading skeleton while loading', (
    WidgetTester tester,
  ) async {
    repository.overviewGate = Completer<void>();
    await tester.pumpWidget(buildTestApp());

    unawaited(cubit.loadInsights());
    await tester.pump();

    expect(find.byType(InsightLoadingSkeleton), findsOneWidget);

    repository.overviewGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('renders error view and retries on tap', (
    WidgetTester tester,
  ) async {
    repository.nextFailure = const NetworkFailure();
    await tester.pumpWidget(buildTestApp());

    await cubit.loadInsights();
    await tester.pumpAndSettle();

    expect(find.byType(InsightErrorView), findsOneWidget);
    expect(find.text('Unable to load insights'), findsOneWidget);

    repository.nextFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(InsightErrorView), findsNothing);
    expect(find.text('Weekly Productivity Score'), findsOneWidget);
  });

  testWidgets('renders empty history view separately from error', (
    WidgetTester tester,
  ) async {
    repository.emptyHistory = true;
    await tester.pumpWidget(buildTestApp());

    await cubit.loadInsights();
    await tester.pumpAndSettle();

    expect(find.byType(InsightEmptyView), findsOneWidget);
    expect(find.text('No productivity history yet'), findsOneWidget);
    expect(find.byType(InsightErrorView), findsNothing);
  });

  testWidgets(
    'renders metrics, switches periods, and selects date from heatmap',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await cubit.loadInsights();
      await tester.pumpAndSettle();

      // Default weekly period
      expect(find.text('Weekly Productivity Score'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('4d'), findsOneWidget);
      expect(find.text('11d'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);
      expect(find.text('+10% vs last wk'), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);

      // Switch to Daily
      await tester.tap(find.text('Daily'));
      await tester.pumpAndSettle();
      expect(find.text('Daily Completion'), findsOneWidget);
      expect(find.text('4 of 5 tasks completed'), findsOneWidget);

      // Switch to Monthly
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Productivity Score'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);

      // Tap heatmap cell for 2026-12-07
      final Finder cellFinder = find.byKey(
        const ValueKey<String>('heatmap_day_2026_12_7'),
      );
      await tester.scrollUntilVisible(
        cellFinder,
        200.0,
        scrollable: find.byType(Scrollable),
      );
      await tester.tap(cellFinder);
      await tester.pumpAndSettle();

      expect(repository.lastSelectedDate, DateTime(2026, 12, 7));
    },
  );
}
