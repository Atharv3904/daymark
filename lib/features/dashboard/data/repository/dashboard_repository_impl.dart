import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:daymark_tracking/features/dashboard/data/model/dashboard_model.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';
import 'package:daymark_tracking/features/dashboard/domain/repository/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _dataSource;

  DashboardRepositoryImpl(this._dataSource);

  @override
  Future<Either<AppFailure, DashboardEntity>> getDashboard(
    GetDashboardParams params,
  ) async {
    try {
      final DashboardModel model = await _dataSource.getDashboard(params);
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  AppFailure _mapExceptionToFailure(AppException e) {
    if (e is NetworkException) {
      return const NetworkFailure();
    }
    if (e is UnauthorizedException) {
      return const SessionExpiredFailure();
    }
    if (e is ValidationException) {
      return ValidationFailure(e.message);
    }
    return ServerFailure(e.message);
  }
}
