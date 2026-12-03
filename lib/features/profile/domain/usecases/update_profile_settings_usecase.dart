import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';

class UpdateProfileSettingsUseCase {
  final ProfileRepository _repository;

  const UpdateProfileSettingsUseCase(this._repository);

  Future<Either<AppFailure, ProfileSettingsEntity>> execute(
    UpdateProfileSettingsParams params,
  ) => _repository.updateProfileSettings(params);
}
