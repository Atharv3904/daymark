import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/delete_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/upload_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final GetProfileUseCase _getProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final UploadProfilePhotoUseCase _uploadProfilePhotoUseCase;
  final DeleteProfilePhotoUseCase _deleteProfilePhotoUseCase;
  final GetProfileSettingsUseCase _getProfileSettingsUseCase;
  final UpdateProfileSettingsUseCase _updateProfileSettingsUseCase;
  final ThemeCubit _themeCubit;

  ProfileCubit(
    this._getProfileUseCase,
    this._updateProfileUseCase,
    this._uploadProfilePhotoUseCase,
    this._deleteProfilePhotoUseCase,
    this._getProfileSettingsUseCase,
    this._updateProfileSettingsUseCase,
    this._themeCubit,
  ) : super(const ProfileState());

  Future<void> loadProfile() async {
    if (state.status == ProfileStatus.loading) return;
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        clearFailure: true,
        clearSuccessMessage: true,
      ),
    );

    final profileResult = await _getProfileUseCase.execute();
    final settingsResult = await _getProfileSettingsUseCase.execute();

    ProfileEntity? loadedProfile = state.profile;
    ProfileSettingsEntity? loadedSettings = state.settings;

    final firstFailure = profileResult.fold((f) => f, (p) {
      loadedProfile = p;
      return null;
    });

    if (firstFailure != null) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          failure: firstFailure,
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    final settingsFailure = settingsResult.fold((f) => f, (s) {
      loadedSettings = s;
      return null;
    });

    if (loadedProfile != null) {
      _themeCubit.setThemePreference(
        loadedSettings?.themePreference ?? loadedProfile!.themePreference,
      );
    }

    if (settingsFailure != null) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          profile: loadedProfile,
          failure: settingsFailure,
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ProfileStatus.loaded,
        profile: loadedProfile,
        settings: loadedSettings,
        clearFailure: true,
        clearSuccessMessage: true,
      ),
    );
  }

  Future<void> updateProfile(UpdateProfileParams params) async {
    if (state.status == ProfileStatus.saving) return;
    emit(
      state.copyWith(
        status: ProfileStatus.saving,
        clearFailure: true,
        clearSuccessMessage: true,
      ),
    );

    final result = await _updateProfileUseCase.execute(params);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.error,
          failure: failure,
          clearSuccessMessage: true,
        ),
      ),
      (profile) {
        final ProfileSettingsEntity? updatedSettings = state.settings == null
            ? null
            : ProfileSettingsEntity(
                timezone: profile.timezone,
                themePreference: state.settings!.themePreference,
                globalNotificationsEnabled:
                    state.settings!.globalNotificationsEnabled,
                dailyReminderEnabled: state.settings!.dailyReminderEnabled,
                dailyReminderTime: state.settings!.dailyReminderTime,
              );
        emit(
          state.copyWith(
            status: ProfileStatus.loaded,
            profile: profile,
            settings: updatedSettings,
            successMessage: 'Profile updated.',
            clearFailure: true,
          ),
        );
      },
    );
  }

  Future<void> uploadPhoto(UploadProfilePhotoParams params) async {
    if (state.status == ProfileStatus.saving) return;
    emit(
      state.copyWith(
        status: ProfileStatus.saving,
        clearFailure: true,
        clearSuccessMessage: true,
      ),
    );

    final result = await _uploadProfilePhotoUseCase.execute(params);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.error,
          failure: failure,
          clearSuccessMessage: true,
        ),
      ),
      (profile) => emit(
        state.copyWith(
          status: ProfileStatus.loaded,
          profile: profile,
          successMessage: 'Profile photo updated.',
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> deletePhoto() async {
    if (state.status == ProfileStatus.saving) return;
    emit(
      state.copyWith(
        status: ProfileStatus.saving,
        clearFailure: true,
        clearSuccessMessage: true,
      ),
    );

    final result = await _deleteProfilePhotoUseCase.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.error,
          failure: failure,
          clearSuccessMessage: true,
        ),
      ),
      (profile) => emit(
        state.copyWith(
          status: ProfileStatus.loaded,
          profile: profile,
          successMessage: 'Profile photo removed.',
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> updateSettings(UpdateProfileSettingsParams params) async {
    if (state.status == ProfileStatus.saving) return;
    emit(
      state.copyWith(
        status: ProfileStatus.saving,
        clearFailure: true,
        clearSuccessMessage: true,
      ),
    );

    final result = await _updateProfileSettingsUseCase.execute(params);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.error,
          failure: failure,
          clearSuccessMessage: true,
        ),
      ),
      (settings) {
        _themeCubit.setThemePreference(settings.themePreference);
        final ProfileEntity? updatedProfile = state.profile == null
            ? null
            : ProfileEntity(
                userId: state.profile!.userId,
                email: state.profile!.email,
                fullName: state.profile!.fullName,
                profilePhotoUrl: state.profile!.profilePhotoUrl,
                timezone: settings.timezone,
                themePreference: settings.themePreference,
              );
        emit(
          state.copyWith(
            status: ProfileStatus.loaded,
            profile: updatedProfile,
            settings: settings,
            successMessage: 'Settings saved.',
            clearFailure: true,
          ),
        );
      },
    );
  }
}
