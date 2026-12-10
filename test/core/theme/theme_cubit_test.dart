import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/storage/theme_storage.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/delete_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/upload_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';

class _InMemoryThemeStorage implements ThemeStorage {
  String? stored;
  bool throwOnRead = false;

  _InMemoryThemeStorage([this.stored]);

  @override
  Future<void> clearThemePreference() async {
    stored = null;
  }

  @override
  Future<String?> getThemePreference() async {
    if (throwOnRead) throw Exception('storage failure');
    return stored;
  }

  @override
  Future<void> saveThemePreference(String preference) async {
    stored = preference;
  }
}

class _ParallelCheckProfileRepository implements ProfileRepository {
  bool getProfileStarted = false;
  bool getSettingsStarted = false;
  final Completer<void> profileCompleter = Completer<void>();
  final Completer<void> settingsCompleter = Completer<void>();

  @override
  Future<Either<AppFailure, ProfileEntity>> getProfile() async {
    getProfileStarted = true;
    await profileCompleter.future;
    return const Right<AppFailure, ProfileEntity>(
      ProfileEntity(
        userId: 'u-1',
        email: 'a@b.com',
        fullName: 'Atharv',
        themePreference: 'dark',
      ),
    );
  }

  @override
  Future<Either<AppFailure, ProfileSettingsEntity>> getProfileSettings() async {
    getSettingsStarted = true;
    await settingsCompleter.future;
    return const Right<AppFailure, ProfileSettingsEntity>(
      ProfileSettingsEntity(themePreference: 'dark'),
    );
  }

  @override
  Future<Either<AppFailure, ProfileEntity>> deleteProfilePhoto() =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, ProfileEntity>> updateProfile(
    UpdateProfileParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, ProfileSettingsEntity>> updateProfileSettings(
    UpdateProfileSettingsParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, ProfileEntity>> uploadProfilePhoto(
    UploadProfilePhotoParams params,
  ) => throw UnimplementedError();
}

void main() {
  test(
    'ThemeCubit.hydrate restores dark, light, and system preferences',
    () async {
      final ThemeCubit darkCubit = ThemeCubit(_InMemoryThemeStorage('dark'));
      await darkCubit.hydrate();
      expect(darkCubit.state, ThemeMode.dark);
      await darkCubit.close();

      final ThemeCubit lightCubit = ThemeCubit(_InMemoryThemeStorage('light'));
      await lightCubit.hydrate();
      expect(lightCubit.state, ThemeMode.light);
      await lightCubit.close();

      final ThemeCubit systemCubit = ThemeCubit(
        _InMemoryThemeStorage('system'),
      );
      await systemCubit.hydrate();
      expect(systemCubit.state, ThemeMode.system);
      await systemCubit.close();
    },
  );

  test('ThemeCubit.hydrate falls back safely to ThemeMode.system on error or empty', () async {
    final ThemeCubit emptyCubit = ThemeCubit(_InMemoryThemeStorage(null));
    await emptyCubit.hydrate();
    expect(emptyCubit.state, ThemeMode.system);
    await emptyCubit.close();

    final _InMemoryThemeStorage failingStorage = _InMemoryThemeStorage()
      ..throwOnRead = true;
    final ThemeCubit failingCubit = ThemeCubit(failingStorage);
    await failingCubit.hydrate();
    expect(failingCubit.state, ThemeMode.system);
    await failingCubit.close();
  });

  test(
    'ThemeCubit persists setThemePreference and clears on resetToDefault',
    () async {
      final _InMemoryThemeStorage storage = _InMemoryThemeStorage();
      final ThemeCubit cubit = ThemeCubit(storage);

      await cubit.setThemePreference('dark');
      expect(cubit.state, ThemeMode.dark);
      expect(storage.stored, 'dark');

      await cubit.resetToDefault();
      expect(cubit.state, ThemeMode.system);
      expect(storage.stored, isNull);
      await cubit.close();
    },
  );

  test('ProfileCubit.loadProfile fetches profile and settings in parallel and persists theme', () async {
    final _InMemoryThemeStorage storage = _InMemoryThemeStorage();
    final ThemeCubit themeCubit = ThemeCubit(storage);
    final _ParallelCheckProfileRepository repo =
        _ParallelCheckProfileRepository();
    final ProfileCubit profileCubit = ProfileCubit(
      GetProfileUseCase(repo),
      UpdateProfileUseCase(repo),
      UploadProfilePhotoUseCase(repo),
      DeleteProfilePhotoUseCase(repo),
      GetProfileSettingsUseCase(repo),
      UpdateProfileSettingsUseCase(repo),
      themeCubit,
    );

    final Future<void> loadFuture = profileCubit.loadProfile();
    await Future<void>.delayed(Duration.zero);

    expect(repo.getProfileStarted, isTrue);
    expect(repo.getSettingsStarted, isTrue);

    repo.profileCompleter.complete();
    repo.settingsCompleter.complete();
    await loadFuture;

    expect(profileCubit.state, isA<ProfileLoaded>());
    expect(themeCubit.state, ThemeMode.dark);
    expect(storage.stored, 'dark');

    await profileCubit.close();
    await themeCubit.close();
  });
}
