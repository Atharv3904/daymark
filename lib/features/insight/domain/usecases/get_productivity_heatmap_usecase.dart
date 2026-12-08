import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';

class GetProductivityHeatmapUseCase {
  final InsightRepository _repository;

  const GetProductivityHeatmapUseCase(this._repository);

  Future<Either<AppFailure, List<HeatmapDayEntity>>> execute(
    GetProductivityHeatmapParams params,
  ) {
    final String? validationError = params.validate();
    if (validationError != null) {
      return Future<Either<AppFailure, List<HeatmapDayEntity>>>.value(
        Left<AppFailure, List<HeatmapDayEntity>>(
          ValidationFailure(validationError),
        ),
      );
    }
    return _repository.getHeatmap(params);
  }
}
