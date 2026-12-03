import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';

class DeleteProfilePhotoUseCase {
  final ProfileRepository _repository;

  const DeleteProfilePhotoUseCase(this._repository);

  Future<Either<AppFailure, ProfileEntity>> execute() =>
      _repository.deleteProfilePhoto();
}
