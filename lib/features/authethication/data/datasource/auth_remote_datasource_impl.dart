import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/features/authethication/data/datasource/auth_remote_datasource.dart';
import 'package:daymark_tracking/features/authethication/data/model/auth_session_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/change_password_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/delete_account_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/forgot_password_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/login_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/registration_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/reset_password_request_model.dart';
import 'package:daymark_tracking/features/authethication/data/model/verify_email_request_model.dart';

/// REST implementation of [AuthRemoteDataSource] communicating with FastAPI
/// exclusively via [DioClient].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _client;

  AuthRemoteDataSourceImpl(this._client);

  static const String _registerPath = '/api/v1/auth/register';
  static const String _loginPath = '/api/v1/auth/login';
  static const String _mePath = '/api/v1/auth/me';
  static const String _refreshPath = '/api/v1/auth/refresh';
  static const String _forgotPasswordPath = '/api/v1/auth/forgot-password';
  static const String _resetPasswordPath = '/api/v1/auth/reset-password';
  static const String _changePasswordPath = '/api/v1/auth/change-password';
  static const String _deleteAccountPath = '/api/v1/auth/delete-account';
  static const String _verifyEmailPath = '/api/v1/auth/verify-email';
  static const String _signOutPath = '/api/v1/auth/logout';

  @override
  Future<AuthSessionModel> register(RegistrationRequestModel model) async {
    try {
      final Response<dynamic> response = await _client.dio.post(
        _registerPath,
        data: model.toJson(),
      );
      return _parseSession(response.data);
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<AuthSessionModel> login(LoginRequestModel model) async {
    try {
      final Response<dynamic> response = await _client.dio.post(
        _loginPath,
        data: model.toJson(),
      );
      return _parseSession(response.data);
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<AuthSessionModel> getCurrentUser() async {
    try {
      final Response<dynamic> response = await _client.dio.get(_mePath);
      if (response.data is Map<String, dynamic>) {
        return const AuthSessionModel(isEmailVerified: true);
      }
      throw const AppUnknownAuthException('Unexpected session response.');
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<AuthSessionModel> refreshSession(String refreshToken) async {
    try {
      final Response<dynamic> response = await _client.dio.post(
        _refreshPath,
        data: <String, dynamic>{'refresh_token': refreshToken},
      );
      return _parseSession(response.data);
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(ForgotPasswordRequestModel model) async {
    try {
      await _client.dio.post(_forgotPasswordPath, data: model.toJson());
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel model) async {
    try {
      await _client.dio.post(_resetPasswordPath, data: model.toJson());
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<void> changePassword(ChangePasswordRequestModel model) async {
    try {
      await _client.dio.post(_changePasswordPath, data: model.toJson());
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<void> deleteAccount(DeleteAccountRequestModel model) async {
    try {
      await _client.dio.post(_deleteAccountPath, data: model.toJson());
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<AuthSessionModel> verifyEmail(VerifyEmailRequestModel model) async {
    try {
      final Response<dynamic> response = await _client.dio.post(
        _verifyEmailPath,
        data: model.toJson(),
      );
      return _parseSession(response.data);
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  @override
  Future<void> signOut({
    bool global = false,
    String? refreshToken,
    String? accessToken,
  }) async {
    try {
      await _client.dio.post(
        _signOutPath,
        data: <String, dynamic>{
          'global': global,
          'refresh_token': ?refreshToken,
        },
        options: accessToken != null && accessToken.isNotEmpty
            ? Options(
                headers: <String, dynamic>{
                  'Authorization': 'Bearer $accessToken',
                },
              )
            : null,
      );
    } on DioException catch (e) {
      throw _mapToAuthException(DioClient.mapDioException(e));
    }
  }

  AuthSessionModel _parseSession(dynamic data) {
    if (data is Map<String, dynamic>) {
      return AuthSessionModel.fromJson(data);
    }
    throw const AppUnknownAuthException('Unexpected authentication response.');
  }

  AppException _mapToAuthException(AppException error) {
    if (error is NetworkException) {
      return AppNetworkException(error.message);
    }
    if (error is ConflictException) {
      return AppUserAlreadyExistsException(error.message);
    }
    if (error is UnauthorizedException) {
      return AppInvalidCredentialsException(error.message);
    }
    if (error is ForbiddenException) {
      final String msg = error.message.toLowerCase();
      if (msg.contains('verif')) {
        return AppEmailNotVerifiedException(error.message);
      }
      return AppUnknownAuthException(error.message, error.statusCode);
    }
    if (error is ValidationException) {
      final String msg = error.message.toLowerCase();
      if (msg.contains('weak') || msg.contains('8 characters')) {
        return AppWeakPasswordException(error.message);
      }
      if (msg.contains('reset') || msg.contains('token')) {
        return AppInvalidCredentialsException(error.message);
      }
      return AppUnknownAuthException(error.message, error.statusCode);
    }
    if (error is RateLimitException || error is ServerException) {
      return error;
    }
    return AppUnknownAuthException(error.message, error.statusCode);
  }
}
