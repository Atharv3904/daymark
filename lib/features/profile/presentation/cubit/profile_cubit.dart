import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/notifications/notification_service.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/delete_account_usecase.dart';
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
  final DeleteAccountUseCase? _deleteAccountUseCase;
  final NotificationService? _notificationService;

  ProfileCubit(
    this._getProfileUseCase,
    this._updateProfileUseCase,
    this._uploadProfilePhotoUseCase,
    this._deleteProfilePhotoUseCase,
    this._getProfileSettingsUseCase,
    this._updateProfileSettingsUseCase,
    this._themeCubit, [
    this._deleteAccountUseCase,
    this._notificationService,
  ]) : super(const ProfileInitial());

  Future<void> loadProfile() async {
    if (state is ProfileLoading) return;
    emit(
      ProfileLoading(
        profile: state.currentProfile,
        settings: state.currentSettings,
      ),
    );

    final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
      _getProfileUseCase.execute(),
      _getProfileSettingsUseCase.execute(),
    ]);
    final Either<AppFailure, ProfileEntity> profileResult =
        results[0] as Either<AppFailure, ProfileEntity>;
    final Either<AppFailure, ProfileSettingsEntity> settingsResult =
        results[1] as Either<AppFailure, ProfileSettingsEntity>;

    ProfileEntity? loadedProfile = state.currentProfile;
    ProfileSettingsEntity? loadedSettings = state.currentSettings;

    final AppFailure? profileFailure = profileResult.fold((f) => f, (p) {
      loadedProfile = p;
      return null;
    });

    if (profileFailure != null || loadedProfile == null) {
      emit(
        ProfileError(
          failure: profileFailure ?? const ServerFailure(),
          profile: loadedProfile,
          settings: loadedSettings,
        ),
      );
      return;
    }

    final AppFailure? settingsFailure = settingsResult.fold((f) => f, (s) {
      loadedSettings = s;
      return null;
    });

    _themeCubit.setThemePreference(
      loadedSettings?.themePreference ?? loadedProfile!.themePreference,
    );

    if (settingsFailure != null || loadedSettings == null) {
      emit(
        ProfileError(
          failure: settingsFailure ?? const ServerFailure(),
          profile: loadedProfile,
          settings: loadedSettings,
        ),
      );
      return;
    }

    emit(ProfileLoaded(profile: loadedProfile!, settings: loadedSettings!));
    await _reconcileNotifications(loadedSettings!);
  }

  Future<void> updateProfile(UpdateProfileParams params) async {
    if (state is ProfileSaving) return;
    final ProfileEntity? profile = state.currentProfile;
    final ProfileSettingsEntity? settings = state.currentSettings;
    if (profile == null || settings == null) return;

    emit(ProfileSaving(profile: profile, settings: settings));
    final result = await _updateProfileUseCase.execute(params);
    await result.fold(
      (failure) async => emit(
        ProfileError(failure: failure, profile: profile, settings: settings),
      ),
      (updatedProfile) async {
        final ProfileSettingsEntity nextSettings = ProfileSettingsEntity(
          timezone: updatedProfile.timezone,
          themePreference: settings.themePreference,
          globalNotificationsEnabled: settings.globalNotificationsEnabled,
          dailyReminderEnabled: settings.dailyReminderEnabled,
          dailyReminderTime: settings.dailyReminderTime,
        );
        String? warning;
        if (updatedProfile.timezone != profile.timezone) {
          warning = await _reconcileNotifications(nextSettings);
        }
        emit(
          ProfileActionSuccess(
            profile: updatedProfile,
            settings: nextSettings,
            message: 'Profile updated.',
            warning: warning,
          ),
        );
      },
    );
  }

  Future<void> uploadPhoto(UploadProfilePhotoParams params) {
    return _runProfileMutation(
      action: () => _uploadProfilePhotoUseCase.execute(params),
      successMessage: 'Profile photo updated.',
    );
  }

  Future<void> deletePhoto() {
    return _runProfileMutation(
      action: () => _deleteProfilePhotoUseCase.execute(),
      successMessage: 'Profile photo removed.',
    );
  }

  Future<void> updateSettings(UpdateProfileSettingsParams params) async {
    if (state is ProfileSaving) return;
    final ProfileEntity? profile = state.currentProfile;
    final ProfileSettingsEntity? settings = state.currentSettings;
    if (profile == null || settings == null) return;

    emit(ProfileSaving(profile: profile, settings: settings));
    final result = await _updateProfileSettingsUseCase.execute(params);
    await result.fold(
      (failure) async => emit(
        ProfileError(failure: failure, profile: profile, settings: settings),
      ),
      (updatedSettings) async {
        _themeCubit.setThemePreference(updatedSettings.themePreference);
        final String? warning = await _reconcileNotifications(updatedSettings);
        final ProfileEntity updatedProfile = ProfileEntity(
          userId: profile.userId,
          email: profile.email,
          fullName: profile.fullName,
          profilePhotoUrl: profile.profilePhotoUrl,
          timezone: updatedSettings.timezone,
          themePreference: updatedSettings.themePreference,
        );
        emit(
          ProfileActionSuccess(
            profile: updatedProfile,
            settings: updatedSettings,
            message: 'Settings saved.',
            warning: warning,
          ),
        );
      },
    );
  }

  Future<void> deleteAccount(String password) async {
    if (state is ProfileSaving) return;
    final ProfileEntity? profile = state.currentProfile;
    final ProfileSettingsEntity? settings = state.currentSettings;
    final DeleteAccountUseCase? useCase = _deleteAccountUseCase;
    if (useCase == null) {
      emit(
        ProfileError(
          failure: const UnknownAuthFailure(
            'Account deletion is not configured.',
          ),
          profile: profile,
          settings: settings,
        ),
      );
      return;
    }

    if (profile != null && settings != null) {
      emit(ProfileSaving(profile: profile, settings: settings));
    }
    final result = await useCase.execute(
      DeleteAccountParams(password: password),
    );
    await result.fold(
      (failure) async => emit(
        ProfileError(failure: failure, profile: profile, settings: settings),
      ),
      (_) async {
        await _notificationService?.cancelAll();
        emit(const ProfileAccountDeleted());
      },
    );
  }

  Future<String?> _reconcileNotifications(
    ProfileSettingsEntity settings,
  ) async {
    final NotificationService? service = _notificationService;
    if (service == null) return null;
    final NotificationReconcileResult result = await service
        .reconcileDailyReminder(
          globalEnabled: settings.globalNotificationsEnabled,
          dailyEnabled: settings.dailyReminderEnabled,
          timeHHmm: settings.dailyReminderTime,
          timezone: settings.timezone,
        );
    return result.hasWarning ? result.message : null;
  }

  Future<void> _runProfileMutation({
    required Future<Either<AppFailure, ProfileEntity>> Function() action,
    required String successMessage,
    ProfileSettingsEntity Function(ProfileEntity, ProfileSettingsEntity)?
    syncSettings,
  }) async {
    if (state is ProfileSaving) return;
    final ProfileEntity? profile = state.currentProfile;
    final ProfileSettingsEntity? settings = state.currentSettings;
    if (profile == null || settings == null) return;

    emit(ProfileSaving(profile: profile, settings: settings));
    final result = await action();
    result.fold(
      (failure) => emit(
        ProfileError(failure: failure, profile: profile, settings: settings),
      ),
      (updatedProfile) {
        final ProfileSettingsEntity nextSettings = syncSettings != null
            ? syncSettings(updatedProfile, settings)
            : settings;
        emit(
          ProfileActionSuccess(
            profile: updatedProfile,
            settings: nextSettings,
            message: successMessage,
          ),
        );
      },
    );
  }

  void reset() => emit(const ProfileInitial());
}
