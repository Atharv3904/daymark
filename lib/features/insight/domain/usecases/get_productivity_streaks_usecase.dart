import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';

class GetProductivityStreaksUseCase {
  final InsightRepository _repository;

  const GetProductivityStreaksUseCase(this._repository);

  Future<Either<AppFailure, StreakSummaryEntity>> execute() {
    return _repository.getStreaks();
  }
}
