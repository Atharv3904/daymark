import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/features/authethication/data/datasource/auth_remote_datasource.dart';
import 'package:daymark_tracking/features/authethication/data/model/auth_session_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/forgot_password_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/login_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/registration_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/reset_password_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/verify_email_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/repository/auth_repository_impl.dart';
import 'package:daymark_tracking/features/authethication/domain/entity/auth_session_entity.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';

class _FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  AppException? errorToThrow;
  AuthSessionModel sessionToReturn = const AuthSessionModel(
    accessToken: 'token-abc',
    refreshToken: 'refresh-xyz',
    isEmailVerified: true,
  );
  bool signOutCalled = false;
  String? lastSignOutRefreshToken;
  String? lastSignOutAccessToken;
  bool? tokensClearedBeforeRemoteSignOut;
  _FakeTokenStorage? storageRef;

  @override
  Future<AuthSessionModel> register(RegistrationRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
    return sessionToReturn;
  }

  @override
  Future<AuthSessionModel> login(LoginRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
    return sessionToReturn;
  }

  @override
  Future<void> sendPasswordResetEmail(ForgotPasswordRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<AuthSessionModel> verifyEmail(VerifyEmailRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
    return sessionToReturn;
  }

  @override
  Future<AuthSessionModel> getCurrentUser() async {
    if (errorToThrow != null) throw errorToThrow!;
    return sessionToReturn;
  }

  @override
  Future<void> signOut({
    bool global = false,
    String? refreshToken,
    String? accessToken,
  }) async {
    signOutCalled = true;
    lastSignOutRefreshToken = refreshToken;
    lastSignOutAccessToken = accessToken;
    if (storageRef != null) {
      tokensClearedBeforeRemoteSignOut =
          storageRef!.accessToken == null && storageRef!.refreshToken == null;
    }
    if (errorToThrow != null) throw errorToThrow!;
  }
}

class _FakeTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

void main() {
  late _FakeAuthRemoteDataSource dataSource;
  late _FakeTokenStorage tokenStorage;
  late AuthRepositoryImpl repository;

  setUp(() {
    dataSource = _FakeAuthRemoteDataSource();
    tokenStorage = _FakeTokenStorage();
    repository = AuthRepositoryImpl(dataSource, tokenStorage);
  });

  test('login persists tokens and returns authenticated session', () async {
    final Either<AppFailure, AuthSessionEntity> result = await repository.login(
      const LoginParams(email: 'a@b.com', password: 'password123'),
    );

    expect(result.isRight(), isTrue);
    expect(tokenStorage.accessToken, 'token-abc');
    expect(tokenStorage.refreshToken, 'refresh-xyz');
  });

  test(
    'register maps AppUserAlreadyExistsException to UserAlreadyExistsFailure',
    () async {
      dataSource.errorToThrow = const AppUserAlreadyExistsException();

      final Either<AppFailure, AuthSessionEntity> result = await repository
          .register(
            const RegisterParams(email: 'a@b.com', password: 'password123'),
          );

      expect(result, isA<Left<AppFailure, AuthSessionEntity>>());
      result.fold(
        (failure) => expect(failure, isA<UserAlreadyExistsFailure>()),
        (_) => fail('Expected failure'),
      );
    },
  );

  test('checkSession returns unauthenticated when no token stored', () async {
    final result = await repository.checkSession();
    result.fold(
      (_) => fail('Expected Right'),
      (session) => expect(session.isAuthenticated, isFalse),
    );
  });

  test('signOut calls backend logout and clears stored tokens', () async {
    dataSource.storageRef = tokenStorage;
    tokenStorage.accessToken = 'token-abc';
    tokenStorage.refreshToken = 'refresh-xyz';
    final result = await repository.signOut();

    expect(result, const Right<AppFailure, void>(null));
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
    expect(dataSource.signOutCalled, isTrue);
    expect(dataSource.lastSignOutRefreshToken, 'refresh-xyz');
    expect(dataSource.lastSignOutAccessToken, 'token-abc');
    expect(dataSource.tokensClearedBeforeRemoteSignOut, isTrue);
  });

  test('signOut clears local tokens even when backend logout fails', () async {
    tokenStorage.accessToken = 'token-abc';
    tokenStorage.refreshToken = 'refresh-xyz';
    dataSource.errorToThrow = const NetworkException('offline');

    final result = await repository.signOut();

    expect(result.isLeft(), isTrue);
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
  });

  test(
    'checkSession validates stored token via /me and clears on 401',
    () async {
      tokenStorage.accessToken = 'expired-token';
      dataSource.errorToThrow = const AppInvalidCredentialsException();

      final result = await repository.checkSession();
      result.fold(
        (_) => fail('Expected Right'),
        (session) => expect(session.isAuthenticated, isFalse),
      );
      expect(tokenStorage.accessToken, isNull);
    },
  );

  test(
    'AuthSessionModel parses backend 201 unverified registration payload',
    () {
      final AuthSessionModel model = AuthSessionModel.fromJson(
        <String, dynamic>{
          'user_id': '11111111-1111-1111-1111-111111111111',
          'email': 'user@example.com',
          'email_verified': false,
          'access_token': null,
          'refresh_token': null,
        },
      );
      final AuthSessionEntity entity = model.toEntity();

      expect(entity.isAuthenticated, isFalse);
      expect(entity.isEmailVerified, isFalse);
    },
  );

  test(
    'AuthSessionModel parses backend 201 unverified registration payload',
    () {
      final AuthSessionModel model = AuthSessionModel.fromJson(
        <String, dynamic>{
          'user_id': '11111111-1111-1111-1111-111111111111',
          'email': 'user@example.com',
          'email_verified': false,
          'access_token': null,
          'refresh_token': null,
        },
      );
      final AuthSessionEntity entity = model.toEntity();

      expect(entity.isAuthenticated, isFalse);
      expect(entity.isEmailVerified, isFalse);
    },
  );
}
