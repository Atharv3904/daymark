import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';

abstract class DashboardRepository {
  Future<Either<AppFailure, DashboardEntity>> getDashboard(
    GetDashboardParams params,
  );
}
