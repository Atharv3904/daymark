import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';

abstract class ProfileRepository {
  Future<Either<AppFailure, ProfileEntity>> getProfile();
  Future<Either<AppFailure, ProfileEntity>> updateProfile(
    UpdateProfileParams params,
  );
  Future<Either<AppFailure, ProfileEntity>> uploadProfilePhoto(
    UploadProfilePhotoParams params,
  );
  Future<Either<AppFailure, ProfileEntity>> deleteProfilePhoto();
  Future<Either<AppFailure, ProfileSettingsEntity>> getProfileSettings();
  Future<Either<AppFailure, ProfileSettingsEntity>> updateProfileSettings(
    UpdateProfileSettingsParams params,
  );
}
