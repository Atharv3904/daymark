import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/data/datasource/profile_remote_datasource.dart';
import 'package:daymark_tracking/features/profile/data/model/profile_model.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _dataSource;

  ProfileRepositoryImpl(this._dataSource);

  @override
  Future<Either<AppFailure, ProfileEntity>> getProfile() async {
    try {
      final ProfileModel model = await _dataSource.getProfile();
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, ProfileEntity>> updateProfile(
    UpdateProfileParams params,
  ) async {
    try {
      final ProfileModel model = await _dataSource.updateProfile(params);
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, ProfileEntity>> uploadProfilePhoto(
    UploadProfilePhotoParams params,
  ) async {
    try {
      final ProfileModel model = await _dataSource.uploadProfilePhoto(params);
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, ProfileEntity>> deleteProfilePhoto() async {
    try {
      final ProfileModel model = await _dataSource.deleteProfilePhoto();
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, ProfileSettingsEntity>> getProfileSettings() async {
    try {
      final ProfileSettingsModel model = await _dataSource.getProfileSettings();
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, ProfileSettingsEntity>> updateProfileSettings(
    UpdateProfileSettingsParams params,
  ) async {
    try {
      final ProfileSettingsModel model = await _dataSource
          .updateProfileSettings(params);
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
    if (e is RateLimitException) {
      return const RateLimitFailure();
    }
    if (e is ServerException) {
      return ServerFailure(e.message);
    }
    return ServerFailure(e.message);
  }
}
