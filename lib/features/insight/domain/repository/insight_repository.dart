import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';

abstract class InsightRepository {
  Future<Either<AppFailure, ProductivityOverviewEntity>> getOverview(
    GetProductivityOverviewParams params,
  );

  Future<Either<AppFailure, WeeklyProductivityEntity>> getWeekly(
    GetWeeklyProductivityParams params,
  );

  Future<Either<AppFailure, StreakSummaryEntity>> getStreaks();

  Future<Either<AppFailure, List<HeatmapDayEntity>>> getHeatmap(
    GetProductivityHeatmapParams params,
  );
}
