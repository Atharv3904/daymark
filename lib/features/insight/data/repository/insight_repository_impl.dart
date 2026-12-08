import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/data/datasource/insight_remote_datasource.dart';
import 'package:daymark_tracking/features/insight/data/model/heatmap_day_model.dart';
import 'package:daymark_tracking/features/insight/data/model/productivity_overview_model.dart';
import 'package:daymark_tracking/features/insight/data/model/streak_summary_model.dart';
import 'package:daymark_tracking/features/insight/data/model/weekly_productivity_model.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';

class InsightRepositoryImpl implements InsightRepository {
  final InsightRemoteDataSource _dataSource;

  InsightRepositoryImpl(this._dataSource);

  @override
  Future<Either<AppFailure, ProductivityOverviewEntity>> getOverview(
    GetProductivityOverviewParams params,
  ) {
    return _execute<ProductivityOverviewEntity>(() async {
      final ProductivityOverviewModel model = await _dataSource.getOverview(
        params,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, WeeklyProductivityEntity>> getWeekly(
    GetWeeklyProductivityParams params,
  ) {
    return _execute<WeeklyProductivityEntity>(() async {
      final WeeklyProductivityModel model = await _dataSource.getWeekly(params);
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, StreakSummaryEntity>> getStreaks() {
    return _execute<StreakSummaryEntity>(() async {
      final StreakSummaryModel model = await _dataSource.getStreaks();
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, List<HeatmapDayEntity>>> getHeatmap(
    GetProductivityHeatmapParams params,
  ) {
    return _execute<List<HeatmapDayEntity>>(() async {
      final List<HeatmapDayModel> models = await _dataSource.getHeatmap(params);
      return models.map((HeatmapDayModel m) => m.toEntity()).toList();
    });
  }

  Future<Either<AppFailure, T>> _execute<T>(Future<T> Function() action) async {
    try {
      final T result = await action();
      return Right<AppFailure, T>(result);
    } on AppException catch (e) {
      return Left<AppFailure, T>(_mapExceptionToFailure(e));
    } catch (_) {
      return Left<AppFailure, T>(const ServerFailure());
    }
  }

  AppFailure _mapExceptionToFailure(AppException e) {
    if (e is NetworkException) {
      return const NetworkFailure();
    }
    if (e is UnauthorizedException) {
      return const SessionExpiredFailure();
    }
    if (e is ValidationException || e is ConflictException) {
      return ValidationFailure(e.message);
    }
    if (e is RateLimitException) {
      return const RateLimitFailure();
    }
    return ServerFailure(e.message);
  }
}
