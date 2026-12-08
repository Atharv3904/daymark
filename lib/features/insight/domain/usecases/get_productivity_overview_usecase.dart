import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';

class GetProductivityOverviewUseCase {
  final InsightRepository _repository;

  const GetProductivityOverviewUseCase(this._repository);

  Future<Either<AppFailure, ProductivityOverviewEntity>> execute(
    GetProductivityOverviewParams params,
  ) {
    return _repository.getOverview(params);
  }
}
