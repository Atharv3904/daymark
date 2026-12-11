import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/features/authethication/data/datasource/auth_remote_datasource.dart';
import 'package:daymark_tracking/features/authethication/data/model/auth_session_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/change_password_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/delete_account_request_model.dart';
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
  bool refreshSessionCalled = false;
  bool getCurrentUserCalled = false;
  AppException? refreshErrorToThrow;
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
  Future<void> changePassword(ChangePasswordRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> deleteAccount(DeleteAccountRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<AuthSessionModel> verifyEmail(VerifyEmailRequestModel model) async {
    if (errorToThrow != null) throw errorToThrow!;
    return sessionToReturn;
  }

  @override
  Future<AuthSessionModel> getCurrentUser() async {
    getCurrentUserCalled = true;
    if (errorToThrow != null) throw errorToThrow!;
    return sessionToReturn;
  }

  @override
  Future<AuthSessionModel> refreshSession(String refreshToken) async {
    refreshSessionCalled = true;
    if (refreshErrorToThrow != null) throw refreshErrorToThrow!;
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
    'checkSession recovers via refresh token when access token is missing',
    () async {
      tokenStorage.accessToken = null;
      tokenStorage.refreshToken = 'valid-refresh';
      dataSource.sessionToReturn = const AuthSessionModel(
        accessToken: 'new-access',
        refreshToken: 'new-refresh',
        isEmailVerified: true,
      );

      final result = await repository.checkSession();

      result.fold(
        (_) => fail('Expected Right'),
        (session) => expect(session.isAuthenticated, isTrue),
      );
      expect(dataSource.refreshSessionCalled, isTrue);
      expect(dataSource.getCurrentUserCalled, isTrue);
      expect(tokenStorage.accessToken, 'new-access');
      expect(tokenStorage.refreshToken, 'new-refresh');
    },
  );

  test(
    'checkSession clears invalid refresh token when recovery fails with 401',
    () async {
      tokenStorage.accessToken = null;
      tokenStorage.refreshToken = 'revoked-refresh';
      dataSource.refreshErrorToThrow = const AppInvalidCredentialsException();

      final result = await repository.checkSession();

      result.fold(
        (_) => fail('Expected Right'),
        (session) => expect(session.isAuthenticated, isFalse),
      );
      expect(dataSource.refreshSessionCalled, isTrue);
      expect(dataSource.getCurrentUserCalled, isFalse);
      expect(tokenStorage.accessToken, isNull);
      expect(tokenStorage.refreshToken, isNull);
    },
  );

  test('checkSession returns NetworkFailure without clearing refresh token on offline recovery', () async {
    tokenStorage.accessToken = null;
    tokenStorage.refreshToken = 'valid-refresh';
    dataSource.refreshErrorToThrow = const AppNetworkException('offline');

    final result = await repository.checkSession();

    expect(result.isLeft(), isTrue);
    expect(tokenStorage.refreshToken, 'valid-refresh');
  });

  test('resetPassword clears local tokens on success', () async {
    tokenStorage.accessToken = 'stale-access';
    tokenStorage.refreshToken = 'stale-refresh';

    final result = await repository.resetPassword(
      const ResetPasswordParams(
        token: 'valid-reset-token',
        newPassword: 'newpassword123',
      ),
    );

    expect(result, const Right<AppFailure, void>(null));
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
  });

  test('resetPassword maps invalid/expired token to InvalidResetLinkFailure without clearing tokens', () async {
    tokenStorage.accessToken = 'valid-access';
    tokenStorage.refreshToken = 'valid-refresh';
    dataSource.errorToThrow = const AppInvalidCredentialsException(
      'Reset token expired',
    );

    final result = await repository.resetPassword(
      const ResetPasswordParams(
        token: 'expired-reset-token',
        newPassword: 'newpassword123',
      ),
    );

    expect(result, const Left<AppFailure, void>(InvalidResetLinkFailure()));
    expect(tokenStorage.accessToken, 'valid-access');
    expect(tokenStorage.refreshToken, 'valid-refresh');
  });

  test('changePassword clears local tokens on success', () async {
    tokenStorage.accessToken = 'active-access';
    tokenStorage.refreshToken = 'active-refresh';

    final result = await repository.changePassword(
      const ChangePasswordParams(
        currentPassword: 'oldpassword123',
        newPassword: 'newpassword123',
      ),
    );

    expect(result, const Right<AppFailure, void>(null));
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
  });

  test('changePassword maps wrong password to InvalidCredentialsFailure without clearing tokens', () async {
    tokenStorage.accessToken = 'active-access';
    tokenStorage.refreshToken = 'active-refresh';
    dataSource.errorToThrow = const AppInvalidCredentialsException(
      'Current password is incorrect.',
    );

    final result = await repository.changePassword(
      const ChangePasswordParams(
        currentPassword: 'wrongpassword',
        newPassword: 'newpassword123',
      ),
    );

    expect(
      result,
      const Left<AppFailure, void>(
        InvalidCredentialsFailure('Current password is incorrect.'),
      ),
    );
    expect(tokenStorage.accessToken, 'active-access');
    expect(tokenStorage.refreshToken, 'active-refresh');
  });

  test(
    'changePassword maps 422 ValidationException to ValidationFailure',
    () async {
      dataSource.errorToThrow = const AppUnknownAuthException(
        'New password must be different from current password.',
        422,
      );

      final result = await repository.changePassword(
        const ChangePasswordParams(
          currentPassword: 'samepassword',
          newPassword: 'samepassword',
        ),
      );

      expect(
        result,
        const Left<AppFailure, void>(
          ValidationFailure(
            'New password must be different from current password.',
          ),
        ),
      );
    },
  );

  test('deleteAccount clears local tokens on success', () async {
    tokenStorage.accessToken = 'active-access';
    tokenStorage.refreshToken = 'active-refresh';

    final result = await repository.deleteAccount(
      const DeleteAccountParams(password: 'mypassword123'),
    );

    expect(result, const Right<AppFailure, void>(null));
    expect(tokenStorage.accessToken, isNull);
    expect(tokenStorage.refreshToken, isNull);
  });

  test('deleteAccount maps wrong password to InvalidCredentialsFailure without clearing tokens', () async {
    tokenStorage.accessToken = 'active-access';
    tokenStorage.refreshToken = 'active-refresh';
    dataSource.errorToThrow = const AppInvalidCredentialsException(
      'Invalid password.',
    );

    final result = await repository.deleteAccount(
      const DeleteAccountParams(password: 'wrongpassword'),
    );

    expect(
      result,
      const Left<AppFailure, void>(
        InvalidCredentialsFailure('Invalid password.'),
      ),
    );
    expect(tokenStorage.accessToken, 'active-access');
    expect(tokenStorage.refreshToken, 'active-refresh');
  });
}
