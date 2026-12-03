import 'package:daymark_tracking/features/profile/data/model/profile_model.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(UpdateProfileParams params);
  Future<ProfileModel> uploadProfilePhoto(UploadProfilePhotoParams params);
  Future<ProfileModel> deleteProfilePhoto();
  Future<ProfileSettingsModel> getProfileSettings();
  Future<ProfileSettingsModel> updateProfileSettings(
    UpdateProfileSettingsParams params,
  );
}
