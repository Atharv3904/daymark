import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';

class GetProfileSettingsUseCase {
  final ProfileRepository _repository;

  const GetProfileSettingsUseCase(this._repository);

  Future<Either<AppFailure, ProfileSettingsEntity>> execute() =>
      _repository.getProfileSettings();
}
