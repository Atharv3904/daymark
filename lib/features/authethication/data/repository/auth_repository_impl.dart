import 'package:dartz/dartz.dart';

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
import 'package:daymark_tracking/features/authethication/domain/entity/auth_session_entity.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';
import 'package:daymark_tracking/features/authethication/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl(this._dataSource, this._tokenStorage);

  @override
  Future<Either<AppFailure, AuthSessionEntity>> register(
    RegisterParams params,
  ) async {
    try {
      final AuthSessionModel result = await _dataSource.register(
        RegistrationRequestModel.fromParams(params),
      );
      await _persistTokensIfPresent(result);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login(
    LoginParams params,
  ) async {
    try {
      final AuthSessionModel result = await _dataSource.login(
        LoginRequestModel.fromParams(params),
      );
      await _persistTokensIfPresent(result);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> sendPasswordResetEmail(
    ForgotPasswordParams params,
  ) async {
    try {
      await _dataSource.sendPasswordResetEmail(
        ForgotPasswordRequestModel.fromParams(params),
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> resetPassword(
    ResetPasswordParams params,
  ) async {
    try {
      await _dataSource.resetPassword(
        ResetPasswordRequestModel.fromParams(params),
      );
      await _tokenStorage.clearTokens();
      return const Right(null);
    } on AppException catch (e) {
      if (e is AppInvalidCredentialsException ||
          e is UnauthorizedException ||
          e is ForbiddenException) {
        return const Left(InvalidResetLinkFailure());
      }
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> changePassword(
    ChangePasswordParams params,
  ) async {
    try {
      await _dataSource.changePassword(
        ChangePasswordRequestModel.fromParams(params),
      );
      await _tokenStorage.clearTokens();
      return const Right(null);
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> deleteAccount(
    DeleteAccountParams params,
  ) async {
    try {
      await _dataSource.deleteAccount(
        DeleteAccountRequestModel.fromParams(params),
      );
      await _tokenStorage.clearTokens();
      return const Right(null);
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, AuthSessionEntity>> verifyEmail(
    VerifyEmailParams params,
  ) async {
    try {
      final AuthSessionModel result = await _dataSource.verifyEmail(
        VerifyEmailRequestModel.fromParams(params),
      );
      await _persistTokensIfPresent(result);
      return Right(result.toEntity());
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, AuthSessionEntity>> checkSession() async {
    try {
      final String? token = await _tokenStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        final String? refreshToken = await _tokenStorage.getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          return const Right(
            AuthSessionEntity(isAuthenticated: false, isEmailVerified: false),
          );
        }
        final AuthSessionModel refreshed = await _dataSource.refreshSession(
          refreshToken,
        );
        await _persistTokensIfPresent(refreshed);
        if (refreshed.accessToken == null || refreshed.accessToken!.isEmpty) {
          await _tokenStorage.clearTokens();
          return const Right(
            AuthSessionEntity(isAuthenticated: false, isEmailVerified: false),
          );
        }
      }
      await _dataSource.getCurrentUser();
      return const Right(
        AuthSessionEntity(isAuthenticated: true, isEmailVerified: true),
      );
    } on AppInvalidCredentialsException {
      await _tokenStorage.clearTokens();
      return const Right(
        AuthSessionEntity(isAuthenticated: false, isEmailVerified: false),
      );
    } on UnauthorizedException {
      await _tokenStorage.clearTokens();
      return const Right(
        AuthSessionEntity(isAuthenticated: false, isEmailVerified: false),
      );
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> signOut({bool global = false}) async {
    final String? refreshToken = await _tokenStorage.getRefreshToken();
    final String? accessToken = await _tokenStorage.getAccessToken();
    await _tokenStorage.clearTokens();
    try {
      await _dataSource.signOut(
        global: global,
        refreshToken: refreshToken,
        accessToken: accessToken,
      );
      return const Right(null);
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownAuthFailure());
    }
  }

  Future<void> _persistTokensIfPresent(AuthSessionModel model) async {
    final String? token = model.accessToken;
    if (token != null && token.isNotEmpty) {
      await _tokenStorage.saveTokens(
        accessToken: token,
        refreshToken: model.refreshToken,
      );
    }
  }

  AppFailure _mapExceptionToFailure(AppException e) {
    if (e is AppUserAlreadyExistsException) {
      return UserAlreadyExistsFailure(e.message);
    }
    if (e is AppWeakPasswordException) {
      return WeakPasswordFailure(e.message);
    }
    if (e is AppInvalidCredentialsException) {
      return InvalidCredentialsFailure(e.message);
    }
    if (e is AppEmailNotVerifiedException) {
      return EmailNotVerifiedFailure(e.message);
    }
    if (e is AppEmailVerificationPendingException) {
      return EmailVerificationPendingFailure(e.message);
    }
    if (e is AppSessionExpiredException) {
      return SessionExpiredFailure(e.message);
    }
    if (e is AppRefreshTokenRevokedException) {
      return RefreshTokenRevokedFailure(e.message);
    }
    if (e is AppNetworkException || e is NetworkException) {
      return const NetworkFailure();
    }
    if (e is RateLimitException) {
      return const RateLimitFailure();
    }
    if (e is ServerException) {
      return const ServerFailure();
    }
    if (e is ValidationException ||
        (e is AppUnknownAuthException && e.statusCode == 422)) {
      return ValidationFailure(e.message);
    }
    return const UnknownAuthFailure();
  }
}
