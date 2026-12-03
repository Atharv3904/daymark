import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';

class UploadProfilePhotoUseCase {
  final ProfileRepository _repository;

  const UploadProfilePhotoUseCase(this._repository);

  Future<Either<AppFailure, ProfileEntity>> execute(
    UploadProfilePhotoParams params,
  ) => _repository.uploadProfilePhoto(params);
}
