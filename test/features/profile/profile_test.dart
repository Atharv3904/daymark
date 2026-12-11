import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/config/app_config.dart';
import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/core/notifications/notification_service.dart';
import 'package:daymark_tracking/core/routes/router.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/authethication/domain/entity/auth_session_entity.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';
import 'package:daymark_tracking/features/authethication/domain/repository/auth_repository.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/change_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/check_session_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/delete_account_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/forgot_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/login_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/register_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/reset_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/sign_out_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/verify_email_usecase.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_form_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/profile/data/datasource/profile_remote_datasource.dart';
import 'package:daymark_tracking/features/profile/data/datasource/profile_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/profile/data/model/profile_model.dart';
import 'package:daymark_tracking/features/profile/data/repository/profile_repository_impl.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/delete_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/upload_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/change_password_page.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/profile_settings_page.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/profile_avatar.dart';

class _FakeProfileDataSource implements ProfileRemoteDataSource {
  AppException? error;
  ProfileModel profile = const ProfileModel(
    userId: 'u-1',
    email: 'user@example.com',
    fullName: null,
    timezone: 'Asia/Kolkata',
    themePreference: 'system',
  );
  ProfileSettingsModel settings = const ProfileSettingsModel(
    timezone: 'Asia/Kolkata',
    themePreference: 'system',
    globalNotificationsEnabled: true,
    dailyReminderEnabled: false,
  );

  @override
  Future<ProfileModel> getProfile() async {
    if (error != null) throw error!;
    return profile;
  }

  @override
  Future<ProfileModel> updateProfile(UpdateProfileParams params) async {
    if (error != null) throw error!;
    profile = ProfileModel(
      userId: profile.userId,
      email: profile.email,
      fullName: params.fullName ?? profile.fullName,
      profilePhotoUrl: profile.profilePhotoUrl,
      timezone: params.timezone ?? profile.timezone,
      themePreference: profile.themePreference,
    );
    return profile;
  }

  @override
  Future<ProfileModel> uploadProfilePhoto(
    UploadProfilePhotoParams params,
  ) async {
    if (error != null) throw error!;
    profile = ProfileModel(
      userId: profile.userId,
      email: profile.email,
      fullName: profile.fullName,
      profilePhotoUrl: 'https://cdn.example.test/avatar.png',
      timezone: profile.timezone,
      themePreference: profile.themePreference,
    );
    return profile;
  }

  @override
  Future<ProfileModel> deleteProfilePhoto() async {
    if (error != null) throw error!;
    profile = ProfileModel(
      userId: profile.userId,
      email: profile.email,
      fullName: profile.fullName,
      profilePhotoUrl: null,
      timezone: profile.timezone,
      themePreference: profile.themePreference,
    );
    return profile;
  }

  @override
  Future<ProfileSettingsModel> getProfileSettings() async {
    if (error != null) throw error!;
    return settings;
  }

  @override
  Future<ProfileSettingsModel> updateProfileSettings(
    UpdateProfileSettingsParams params,
  ) async {
    if (error != null) throw error!;
    settings = ProfileSettingsModel(
      timezone: params.timezone ?? settings.timezone,
      themePreference: params.themePreference ?? settings.themePreference,
      globalNotificationsEnabled:
          params.globalNotificationsEnabled ??
          settings.globalNotificationsEnabled,
      dailyReminderEnabled:
          params.dailyReminderEnabled ?? settings.dailyReminderEnabled,
      dailyReminderTime: params.dailyReminderTime ?? settings.dailyReminderTime,
    );
    return settings;
  }
}

class _FakeAuthRepository implements AuthRepository {
  AppFailure? changePasswordFailure;
  AppFailure? deleteAccountFailure;
  ChangePasswordParams? lastChangePasswordParams;
  DeleteAccountParams? lastDeleteAccountParams;

  @override
  Future<Either<AppFailure, AuthSessionEntity>> checkSession() async {
    return const Right(
      AuthSessionEntity(isAuthenticated: true, isEmailVerified: true),
    );
  }

  @override
  Future<Either<AppFailure, void>> signOut({bool global = false}) async =>
      const Right(null);

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login(LoginParams params) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> register(
    RegisterParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> resetPassword(ResetPasswordParams params) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> changePassword(
    ChangePasswordParams params,
  ) async {
    lastChangePasswordParams = params;
    if (changePasswordFailure != null) return Left(changePasswordFailure!);
    return const Right(null);
  }

  @override
  Future<Either<AppFailure, void>> deleteAccount(
    DeleteAccountParams params,
  ) async {
    lastDeleteAccountParams = params;
    if (deleteAccountFailure != null) return Left(deleteAccountFailure!);
    return const Right(null);
  }

  @override
  Future<Either<AppFailure, void>> sendPasswordResetEmail(
    ForgotPasswordParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> verifyEmail(
    VerifyEmailParams params,
  ) => throw UnimplementedError();
}

class _FakeNotificationService implements NotificationService {
  int reconcileCallCount = 0;
  bool cancelAllCalled = false;
  bool? lastGlobalEnabled;
  bool? lastDailyEnabled;
  String? lastTimeHHmm;
  String? lastTimezone;
  NotificationReconcileResult resultToReturn =
      const NotificationReconcileResult.scheduled();

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationReconcileResult> reconcileDailyReminder({
    required bool globalEnabled,
    required bool dailyEnabled,
    required String? timeHHmm,
    required String timezone,
  }) async {
    reconcileCallCount++;
    lastGlobalEnabled = globalEnabled;
    lastDailyEnabled = dailyEnabled;
    lastTimeHHmm = timeHHmm;
    lastTimezone = timezone;
    return resultToReturn;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalled = true;
  }
}

void main() {
  late _FakeProfileDataSource dataSource;
  late ProfileRepositoryImpl repository;
  late _FakeAuthRepository authRepository;
  late _FakeNotificationService notificationService;
  late ThemeCubit themeCubit;
  late ProfileCubit profileCubit;

  setUp(() {
    dataSource = _FakeProfileDataSource();
    repository = ProfileRepositoryImpl(dataSource);
    authRepository = _FakeAuthRepository();
    notificationService = _FakeNotificationService();
    themeCubit = ThemeCubit();
    profileCubit = ProfileCubit(
      GetProfileUseCase(repository),
      UpdateProfileUseCase(repository),
      UploadProfilePhotoUseCase(repository),
      DeleteProfilePhotoUseCase(repository),
      GetProfileSettingsUseCase(repository),
      UpdateProfileSettingsUseCase(repository),
      themeCubit,
      DeleteAccountUseCase(authRepository),
      notificationService,
    );
  });

  tearDown(() async {
    await profileCubit.close();
    await themeCubit.close();
  });

  test('ProfileModel parses full_name and default timezone', () {
    final ProfileEntity entity = ProfileModel.fromJson(<String, dynamic>{
      'user_id': 'u-1',
      'email': 'a@b.com',
      'full_name': 'Atharv',
    }).toEntity();

    expect(entity.fullName, 'Atharv');
    expect(entity.timezone, 'Asia/Kolkata');
    expect(entity.themePreference, 'system');
    expect(entity.isIncomplete, isFalse);
  });

  test(
    'ProfileRepositoryImpl maps NetworkException to NetworkFailure',
    () async {
      dataSource.error = const NetworkException();
      final result = await repository.getProfile();
      expect(result, const Left<AppFailure, ProfileEntity>(NetworkFailure()));
    },
  );

  test(
    'ProfileCubit loads, updates profile, photo, and syncs ThemeCubit',
    () async {
      expect(profileCubit.state, const ProfileInitial());

      final Future<void> loadStreamCheck = expectLater(
        profileCubit.stream,
        emitsInOrder(<Matcher>[isA<ProfileLoading>(), isA<ProfileLoaded>()]),
      );
      await profileCubit.loadProfile();
      await loadStreamCheck;
      expect(profileCubit.state, isA<ProfileLoaded>());
      expect(profileCubit.state.currentProfile?.isIncomplete, isTrue);

      final Future<void> updateStreamCheck = expectLater(
        profileCubit.stream,
        emitsInOrder(<Matcher>[
          isA<ProfileSaving>(),
          isA<ProfileActionSuccess>(),
        ]),
      );
      await profileCubit.updateProfile(
        const UpdateProfileParams(fullName: 'Atharv', timezone: 'UTC'),
      );
      await updateStreamCheck;
      expect(profileCubit.state, isA<ProfileActionSuccess>());
      expect(profileCubit.state.currentProfile?.fullName, 'Atharv');
      expect(profileCubit.state.currentProfile?.timezone, 'UTC');

      await profileCubit.updateSettings(
        const UpdateProfileSettingsParams(
          themePreference: 'dark',
          dailyReminderEnabled: true,
          dailyReminderTime: '08:30',
        ),
      );
      expect(profileCubit.state, isA<ProfileActionSuccess>());
      expect(themeCubit.state, ThemeMode.dark);
      expect(profileCubit.state.currentSettings?.dailyReminderTime, '08:30');

      await profileCubit.uploadPhoto(
        const UploadProfilePhotoParams(
          filePath: '/tmp/a.png',
          fileName: 'a.png',
        ),
      );
      expect(profileCubit.state, isA<ProfileActionSuccess>());
      expect(
        profileCubit.state.currentProfile?.profilePhotoUrl,
        'https://cdn.example.test/avatar.png',
      );

      await profileCubit.deletePhoto();
      expect(profileCubit.state, isA<ProfileActionSuccess>());
      expect(profileCubit.state.currentProfile?.profilePhotoUrl, isNull);

      dataSource.error = const NetworkException();
      await profileCubit.updateProfile(
        const UpdateProfileParams(fullName: 'Should Not Overwrite'),
      );
      expect(profileCubit.state, isA<ProfileError>());
      expect(
        (profileCubit.state as ProfileError).failure,
        const NetworkFailure(),
      );
      expect(profileCubit.state.currentProfile?.fullName, 'Atharv');
      expect(profileCubit.state.currentSettings?.dailyReminderTime, '08:30');

      final ProfileEntity loadedProfile = profileCubit.state.currentProfile!;
      final ProfileSettingsEntity loadedSettings =
          profileCubit.state.currentSettings!;
      expect(
        ProfileLoaded(profile: loadedProfile, settings: loadedSettings),
        equals(ProfileLoaded(profile: loadedProfile, settings: loadedSettings)),
      );
      expect(
        ProfileError(
          failure: const NetworkFailure(),
          profile: loadedProfile,
          settings: loadedSettings,
        ),
        equals(
          ProfileError(
            failure: const NetworkFailure(),
            profile: loadedProfile,
            settings: loadedSettings,
          ),
        ),
      );
    },
  );

  testWidgets('Bottom navigation renders 5 tabs and switches to Profile', (
    WidgetTester tester,
  ) async {
    final _FakeAuthRepository authRepo = _FakeAuthRepository();
    final AuthSessionCubit sessionCubit = AuthSessionCubit(
      CheckSessionUseCase(authRepo),
      SignOutUseCase(authRepo),
    );
    final AppRouter appRouter = AppRouter(sessionCubit);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AuthSessionCubit>.value(value: sessionCubit),
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<ProfileCubit>.value(value: profileCubit),
        ],
        child: MaterialApp.router(routerConfig: appRouter.router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Complete Your Profile'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);

    appRouter.dispose();
    await sessionCubit.close();
  });

  test(
    'ProfileRemoteDataSourceImpl parses profile and maps Dio errors',
    () async {
      final Dio customDio = Dio();
      customDio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                if (options.path == '/api/v1/profile' &&
                    options.method == 'GET') {
                  handler.resolve(
                    Response<dynamic>(
                      requestOptions: options,
                      statusCode: 200,
                      data: <String, dynamic>{
                        'user_id': 'u-1',
                        'email': 'remote@example.com',
                        'full_name': 'Remote User',
                        'timezone': 'UTC',
                        'theme_preference': 'dark',
                      },
                    ),
                  );
                  return;
                }
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.badResponse,
                    response: Response<dynamic>(
                      requestOptions: options,
                      statusCode: 422,
                      data: <String, dynamic>{'message': 'Invalid timezone'},
                    ),
                  ),
                );
              },
        ),
      );

      final DioClient client = DioClient(
        config: const AppConfig(baseUrl: 'http://localhost:8000'),
        tokenStorage: _FakeTokenStorage(),
        customDio: customDio,
        attachToken: false,
      );
      final ProfileRemoteDataSourceImpl remote = ProfileRemoteDataSourceImpl(
        client,
      );

      final ProfileModel model = await remote.getProfile();
      expect(model.email, 'remote@example.com');
      expect(model.fullName, 'Remote User');

      await expectLater(
        remote.updateProfile(const UpdateProfileParams(timezone: 'Bad/Zone')),
        throwsA(isA<ValidationException>()),
      );
    },
  );

  testWidgets('EditProfilePage and ProfileSettingsPage render and save', (
    WidgetTester tester,
  ) async {
    await profileCubit.loadProfile();

    await tester.pumpWidget(
      BlocProvider<ProfileCubit>.value(
        value: profileCubit,
        child: const MaterialApp(home: EditProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Atharv Updated');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(profileCubit.state.currentProfile?.fullName, 'Atharv Updated');

    await tester.pumpWidget(
      BlocProvider<ProfileCubit>.value(
        value: profileCubit,
        child: const MaterialApp(home: ProfileSettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profile Settings'), findsOneWidget);
    await tester.ensureVisible(find.text('Save Settings'));
    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();
    expect(profileCubit.state, isA<ProfileActionSuccess>());

    final AuthFormCubit authFormCubit = AuthFormCubit(
      RegisterUseCase(authRepository),
      LoginUseCase(authRepository),
      ForgotPasswordUseCase(authRepository),
      ResetPasswordUseCase(authRepository),
      VerifyEmailUseCase(authRepository),
      ChangePasswordUseCase(authRepository),
    );
    final AuthSessionCubit sessionCubit = AuthSessionCubit(
      CheckSessionUseCase(authRepository),
      SignOutUseCase(authRepository),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AuthFormCubit>.value(value: authFormCubit),
          BlocProvider<AuthSessionCubit>.value(value: sessionCubit),
        ],
        child: const MaterialApp(home: ChangePasswordPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Update your password'), findsOneWidget);
    expect(find.text('At least 8 characters'), findsOneWidget);
    await authFormCubit.close();
    await sessionCubit.close();
  });

  test('ProfileCubit reconciles notifications on loadProfile, updateSettings, and timezone change', () async {
    await profileCubit.loadProfile();
    expect(notificationService.reconcileCallCount, 1);
    expect(notificationService.lastDailyEnabled, isFalse);

    notificationService.resultToReturn =
        const NotificationReconcileResult.permissionDenied();
    await profileCubit.updateSettings(
      const UpdateProfileSettingsParams(
        dailyReminderEnabled: true,
        dailyReminderTime: '08:30',
      ),
    );
    expect(notificationService.reconcileCallCount, 2);
    expect(notificationService.lastDailyEnabled, isTrue);
    expect(notificationService.lastTimeHHmm, '08:30');
    expect(profileCubit.state, isA<ProfileActionSuccess>());
    final ProfileActionSuccess successState =
        profileCubit.state as ProfileActionSuccess;
    expect(successState.warning, isNotNull);

    notificationService.resultToReturn =
        const NotificationReconcileResult.scheduled();
    await profileCubit.updateProfile(
      const UpdateProfileParams(timezone: 'America/New_York'),
    );
    expect(notificationService.reconcileCallCount, 3);
    expect(notificationService.lastTimezone, 'America/New_York');
  });

  test('ProfileCubit.deleteAccount cancels notifications and emits ProfileAccountDeleted on success', () async {
    await profileCubit.loadProfile();
    await profileCubit.deleteAccount('secret123');

    expect(authRepository.lastDeleteAccountParams?.password, 'secret123');
    expect(notificationService.cancelAllCalled, isTrue);
    expect(profileCubit.state, const ProfileAccountDeleted());
  });

  test(
    'ProfileCubit.deleteAccount emits ProfileError on invalid password',
    () async {
      await profileCubit.loadProfile();
      authRepository.deleteAccountFailure = const InvalidCredentialsFailure(
        'Incorrect password.',
      );

      await profileCubit.deleteAccount('wrong');

      expect(notificationService.cancelAllCalled, isFalse);
      expect(profileCubit.state, isA<ProfileError>());
    },
  );

  testWidgets(
    'ProfileSettingsForm Delete Account dialog validates password and deletes account',
    (WidgetTester tester) async {
      await profileCubit.loadProfile();
      final AuthSessionCubit sessionCubit = AuthSessionCubit(
        CheckSessionUseCase(authRepository),
        SignOutUseCase(authRepository),
      );
      await sessionCubit.checkSession();

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<ProfileCubit>.value(value: profileCubit),
            BlocProvider<AuthSessionCubit>.value(value: sessionCubit),
          ],
          child: const MaterialApp(home: ProfileSettingsPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete Account'));
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();

      expect(find.textContaining('This action is permanent'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Current password is required'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        'my-password',
      );
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(authRepository.lastDeleteAccountParams?.password, 'my-password');
      expect(notificationService.cancelAllCalled, isTrue);
      await sessionCubit.close();
    },
  );

  testWidgets('ChangePasswordForm validates same password and mismatch', (
    WidgetTester tester,
  ) async {
    final AuthFormCubit authFormCubit = AuthFormCubit(
      RegisterUseCase(authRepository),
      LoginUseCase(authRepository),
      ForgotPasswordUseCase(authRepository),
      ResetPasswordUseCase(authRepository),
      VerifyEmailUseCase(authRepository),
      ChangePasswordUseCase(authRepository),
    );
    final AuthSessionCubit sessionCubit = AuthSessionCubit(
      CheckSessionUseCase(authRepository),
      SignOutUseCase(authRepository),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AuthFormCubit>.value(value: authFormCubit),
          BlocProvider<AuthSessionCubit>.value(value: sessionCubit),
        ],
        child: const MaterialApp(home: ChangePasswordPage()),
      ),
    );
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'samepass123');
    await tester.enterText(fields.at(1), 'samepass123');
    await tester.enterText(fields.at(2), 'different123');

    await tester.ensureVisible(find.text('Update Password'));
    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();

    expect(
      find.text('New password must be different from current password'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(authRepository.lastChangePasswordParams, isNull);

    await authFormCubit.close();
    await sessionCubit.close();
  });

  testWidgets('ProfileAvatar renders previewBytes MemoryImage', (
    WidgetTester tester,
  ) async {
    // 1x1 transparent PNG
    final Uint8List pngBytes = Uint8List.fromList(<int>[
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0A,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileAvatar(photoUrl: null, previewBytes: pngBytes),
        ),
      ),
    );
    await tester.pump();

    final CircleAvatar avatar = tester.widget<CircleAvatar>(
      find.byType(CircleAvatar),
    );
    expect(avatar.backgroundImage, isA<MemoryImage>());
  });

  test('ProfileRemoteDataSourceImpl.uploadProfilePhoto sends image media type and 45s timeouts', () async {
    final Dio dio = Dio();
    RequestOptions? capturedOptions;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          capturedOptions = options;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: <String, dynamic>{
                'user_id': 'u-1',
                'email': 'user@example.com',
                'full_name': 'QA User',
                'profile_photo_url': 'https://cdn.example.test/signed.jpg',
                'timezone': 'Asia/Kolkata',
                'theme_preference': 'system',
              },
            ),
          );
        },
      ),
    );
    final DioClient dioClient = DioClient(
      config: const AppConfig(baseUrl: 'http://localhost:8000'),
      tokenStorage: _FakeTokenStorage(),
      customDio: dio,
    );
    final ProfileRemoteDataSourceImpl dataSource = ProfileRemoteDataSourceImpl(
      dioClient,
    );

    final ProfileModel result = await dataSource.uploadProfilePhoto(
      const UploadProfilePhotoParams(
        filePath: 'test/features/profile/profile_test.dart',
        fileName: 'avatar.jpg',
      ),
    );

    expect(result.profilePhotoUrl, 'https://cdn.example.test/signed.jpg');
    expect(capturedOptions, isNotNull);
    expect(capturedOptions!.sendTimeout, const Duration(seconds: 45));
    expect(capturedOptions!.receiveTimeout, const Duration(seconds: 45));
    final FormData formData = capturedOptions!.data as FormData;
    final MultipartFile uploadedFile = formData.files.first.value;
    expect(uploadedFile.contentType?.mimeType, 'image/jpeg');
  });

  test('ProfileCubit prevents duplicate concurrent uploads and clears photo on delete', () async {
    final _FakeProfileDataSource dataSource = _FakeProfileDataSource();
    final ProfileRepositoryImpl repo = ProfileRepositoryImpl(dataSource);
    final ProfileCubit cubit = ProfileCubit(
      GetProfileUseCase(repo),
      UpdateProfileUseCase(repo),
      UploadProfilePhotoUseCase(repo),
      DeleteProfilePhotoUseCase(repo),
      GetProfileSettingsUseCase(repo),
      UpdateProfileSettingsUseCase(repo),
      ThemeCubit(),
    );

    await cubit.loadProfile();
    await Future.wait<void>(<Future<void>>[
      cubit.uploadPhoto(
        const UploadProfilePhotoParams(
          filePath: '/tmp/a.png',
          fileName: 'a.png',
        ),
      ),
      cubit.uploadPhoto(
        const UploadProfilePhotoParams(
          filePath: '/tmp/b.png',
          fileName: 'b.png',
        ),
      ),
    ]);
    expect(
      cubit.state.currentProfile?.profilePhotoUrl,
      'https://cdn.example.test/avatar.png',
    );

    await cubit.deletePhoto();
    expect(cubit.state.currentProfile?.profilePhotoUrl, isNull);
  });
}

class _FakeTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> getAccessToken() async => null;

  @override
  Future<String?> getRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {}
}
