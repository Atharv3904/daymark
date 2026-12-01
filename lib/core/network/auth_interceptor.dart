import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/storage/token_storage.dart';

/// Authentication interceptor for Dio.
///
/// Attaches the stored Bearer access token when [attachToken] is enabled and
/// handles 401 responses by attempting a single refresh-token exchange.
class AuthInterceptor extends QueuedInterceptor {
  final TokenStorage _tokenStorage;
  final Dio refreshDio;
  final bool attachToken;

  AuthInterceptor(
    this._tokenStorage, {
    required this.refreshDio,
    this.attachToken = true,
  });

  static const Set<String> _publicAuthPaths = <String>{
    '/api/v1/auth/register',
    '/api/v1/auth/login',
    '/api/v1/auth/refresh',
    '/api/v1/auth/forgot-password',
    '/api/v1/auth/reset-password',
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (attachToken && !_publicAuthPaths.contains(options.path)) {
      final String? token = await _tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final int? statusCode = err.response?.statusCode;
    final RequestOptions req = err.requestOptions;
    final bool alreadyRetried = req.extra['auth_retried'] == true;

    if (!attachToken ||
        statusCode != 401 ||
        alreadyRetried ||
        _publicAuthPaths.contains(req.path)) {
      handler.next(err);
      return;
    }

    final String? refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _tokenStorage.clearTokens();
      handler.next(err);
      return;
    }

    try {
      final Response<dynamic> refreshResponse = await refreshDio.post(
        '/api/v1/auth/refresh',
        data: <String, dynamic>{'refresh_token': refreshToken},
      );
      final dynamic data = refreshResponse.data;
      if (data is Map<String, dynamic>) {
        final String? newAccess = data['access_token'] as String?;
        final String? newRefresh = data['refresh_token'] as String?;
        if (newAccess != null && newAccess.isNotEmpty) {
          await _tokenStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh ?? refreshToken,
          );
          req.extra['auth_retried'] = true;
          req.headers['Authorization'] = 'Bearer $newAccess';
          final Response<dynamic> retried = await refreshDio.fetch(req);
          handler.resolve(retried);
          return;
        }
      }
    } catch (_) {
      await _tokenStorage.clearTokens();
    }

    handler.next(err);
  }
}
