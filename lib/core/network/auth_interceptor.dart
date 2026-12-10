import 'dart:async';

import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/storage/token_storage.dart';

/// Authentication interceptor for Dio.
///
/// Attaches the stored Bearer access token when [attachToken] is enabled,
/// coalesces concurrent 401 refresh attempts into a single `/refresh` call,
/// and notifies [onSessionExpired] once when refresh fails or is rejected.
class AuthInterceptor extends QueuedInterceptor {
  final TokenStorage _tokenStorage;
  final Dio refreshDio;
  final bool attachToken;
  final void Function()? onSessionExpired;

  Completer<String?>? _refreshCompleter;
  bool _sessionExpiredNotified = false;

  AuthInterceptor(
    this._tokenStorage, {
    required this.refreshDio,
    this.attachToken = true,
    this.onSessionExpired,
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
        _sessionExpiredNotified = false;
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

    // If another request already refreshed the token after this request was
    // dispatched, retry with the newer token without calling /refresh again.
    final String? storedAccessToken = await _tokenStorage.getAccessToken();
    final dynamic sentAuthorization = req.headers['Authorization'];
    if (storedAccessToken != null &&
        storedAccessToken.isNotEmpty &&
        sentAuthorization != 'Bearer $storedAccessToken') {
      await _retryWithToken(req, storedAccessToken, err, handler);
      return;
    }

    final String? newAccess = await _refreshAccessTokenSingleFlight();
    if (newAccess != null && newAccess.isNotEmpty) {
      await _retryWithToken(req, newAccess, err, handler);
      return;
    }

    handler.next(err);
  }

  Future<void> _retryWithToken(
    RequestOptions req,
    String accessToken,
    DioException originalError,
    ErrorInterceptorHandler handler,
  ) async {
    req.extra['auth_retried'] = true;
    req.headers['Authorization'] = 'Bearer $accessToken';
    try {
      final Response<dynamic> retried = await refreshDio.fetch(req);
      handler.resolve(retried);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(originalError);
    }
  }

  Future<String?> _refreshAccessTokenSingleFlight() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final Completer<String?> completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final String? refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await _notifySessionExpired();
        completer.complete(null);
        return null;
      }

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
          _sessionExpiredNotified = false;
          completer.complete(newAccess);
          return newAccess;
        }
      }

      await _notifySessionExpired();
      completer.complete(null);
      return null;
    } catch (_) {
      await _notifySessionExpired();
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _notifySessionExpired() async {
    await _tokenStorage.clearTokens();
    if (!_sessionExpiredNotified) {
      _sessionExpiredNotified = true;
      onSessionExpired?.call();
    }
  }
}
