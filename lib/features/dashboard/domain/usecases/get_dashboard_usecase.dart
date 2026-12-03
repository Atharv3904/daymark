import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';
import 'package:daymark_tracking/features/dashboard/domain/repository/dashboard_repository.dart';

class GetDashboardUseCase {
  final DashboardRepository _repository;

  const GetDashboardUseCase(this._repository);

  Future<Either<AppFailure, DashboardEntity>> execute([
    GetDashboardParams params = const GetDashboardParams(),
  ]) {
    return _repository.getDashboard(params);
  }
}
