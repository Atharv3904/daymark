import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';

class GetWeeklyProductivityUseCase {
  final InsightRepository _repository;

  const GetWeeklyProductivityUseCase(this._repository);

  Future<Either<AppFailure, WeeklyProductivityEntity>> execute(
    GetWeeklyProductivityParams params,
  ) {
    return _repository.getWeekly(params);
  }
}
