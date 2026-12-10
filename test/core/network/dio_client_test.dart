import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/config/app_config.dart';
import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/auth_interceptor.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';

class _FakeTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;

  _FakeTokenStorage({this.accessToken, this.refreshToken});

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    this.accessToken = accessToken;
    if (refreshToken != null) {
      this.refreshToken = refreshToken;
    }
  }
}

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _MockHttpClientAdapter implements HttpClientAdapter {
  final _AdapterHandler handler;
  _MockHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DioClient', () {
    test('initializes BaseOptions from AppConfig', () {
      const AppConfig config = AppConfig(
        baseUrl: 'http://localhost:8000',
        connectTimeoutMs: 10000,
      );
      final DioClient client = DioClient(
        config: config,
        tokenStorage: _FakeTokenStorage(),
      );

      expect(client.dio.options.baseUrl, 'http://localhost:8000');
      expect(
        client.dio.options.connectTimeout,
        const Duration(milliseconds: 10000),
      );
      expect(client.dio.options.headers['Content-Type'], 'application/json');
    });

    test('mapDioException maps timeouts to NetworkException', () {
      final DioException err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      expect(DioClient.mapDioException(err), isA<NetworkException>());
    });

    test('mapDioException maps 401 to UnauthorizedException', () {
      final RequestOptions req = RequestOptions(path: '/test');
      final DioException err = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: req,
          statusCode: 401,
          data: <String, dynamic>{'detail': 'Invalid credentials'},
        ),
      );

      final AppException mapped = DioClient.mapDioException(err);
      expect(mapped, isA<UnauthorizedException>());
      expect(mapped.message, 'Invalid credentials');
    });

    test('mapDioException extracts FastAPI 422 detail list message', () {
      final RequestOptions req = RequestOptions(path: '/test');
      final DioException err = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: req,
          statusCode: 422,
          data: <String, dynamic>{
            'detail': <Map<String, dynamic>>[
              <String, dynamic>{'msg': 'value is not a valid email address'},
            ],
          },
        ),
      );

      final AppException mapped = DioClient.mapDioException(err);
      expect(mapped, isA<ValidationException>());
      expect(mapped.message, 'value is not a valid email address');
    });

    test('mapDioException maps 500 to ServerException', () {
      final RequestOptions req = RequestOptions(path: '/test');
      final DioException err = DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(requestOptions: req, statusCode: 500),
      );

      expect(DioClient.mapDioException(err), isA<ServerException>());
    });

    test(
      'mapDioException maps 409 structured envelope to ConflictException',
      () {
        final RequestOptions req = RequestOptions(
          path: '/api/v1/auth/register',
        );
        final DioException err = DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: 409,
            data: <String, dynamic>{
              'success': false,
              'message': 'An account with this email already exists.',
              'error_code': 'USER_ALREADY_EXISTS',
              'details': null,
            },
          ),
        );

        final AppException mapped = DioClient.mapDioException(err);
        expect(mapped, isA<ConflictException>());
        expect(mapped.message, 'An account with this email already exists.');
      },
    );

    test(
      'mapDioException maps 409 structured envelope to ConflictException',
      () {
        final RequestOptions req = RequestOptions(
          path: '/api/v1/auth/register',
        );
        final DioException err = DioException(
          requestOptions: req,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: 409,
            data: <String, dynamic>{
              'success': false,
              'message': 'An account with this email already exists.',
              'error_code': 'USER_ALREADY_EXISTS',
              'details': null,
            },
          ),
        );

        final AppException mapped = DioClient.mapDioException(err);
        expect(mapped, isA<ConflictException>());
        expect(mapped.message, 'An account with this email already exists.');
      },
    );

    test(
      'AuthInterceptor coalesces simultaneous 401s into a single /refresh call',
      () async {
        final _FakeTokenStorage storage = _FakeTokenStorage(
          accessToken: 'expired-access',
          refreshToken: 'valid-refresh',
        );
        int refreshCalls = 0;

        ResponseBody jsonResponse(Map<String, dynamic> body, int status) {
          return ResponseBody.fromString(
            jsonEncode(body),
            status,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }

        final _MockHttpClientAdapter adapter = _MockHttpClientAdapter((
          RequestOptions options,
        ) async {
          if (options.path == '/api/v1/auth/refresh') {
            refreshCalls++;
            return jsonResponse(<String, dynamic>{
              'access_token': 'fresh-access',
              'refresh_token': 'fresh-refresh',
            }, 200);
          }
          if (options.headers['Authorization'] == 'Bearer fresh-access') {
            return jsonResponse(<String, dynamic>{'ok': true}, 200);
          }
          return jsonResponse(<String, dynamic>{'detail': 'expired'}, 401);
        });

        final Dio mainDio = Dio(BaseOptions(baseUrl: 'http://localhost:8000'))
          ..httpClientAdapter = adapter;
        final Dio refreshDio = Dio(
          BaseOptions(baseUrl: 'http://localhost:8000'),
        )..httpClientAdapter = adapter;

        mainDio.interceptors.add(
          AuthInterceptor(storage, refreshDio: refreshDio),
        );

        final List<Response<dynamic>> responses = await Future.wait(
          <Future<Response<dynamic>>>[
            mainDio.get('/api/v1/dashboard'),
            mainDio.get('/api/v1/tasks'),
            mainDio.get('/api/v1/profile'),
          ],
        );

        expect(refreshCalls, 1);
        expect(responses.every((r) => r.statusCode == 200), isTrue);
        expect(await storage.getAccessToken(), 'fresh-access');
        expect(await storage.getRefreshToken(), 'fresh-refresh');
      },
    );

    test('AuthInterceptor clears tokens and notifies onSessionExpired once when refresh fails', () async {
      final _FakeTokenStorage storage = _FakeTokenStorage(
        accessToken: 'expired-access',
        refreshToken: 'revoked-refresh',
      );
      int refreshCalls = 0;
      int expiredCallbacks = 0;

      ResponseBody jsonResponse(Map<String, dynamic> body, int status) {
        return ResponseBody.fromString(
          jsonEncode(body),
          status,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }

      final _MockHttpClientAdapter adapter = _MockHttpClientAdapter((
        RequestOptions options,
      ) async {
        if (options.path == '/api/v1/auth/refresh') {
          refreshCalls++;
          return jsonResponse(<String, dynamic>{
            'detail': 'Refresh token revoked',
          }, 401);
        }
        return jsonResponse(<String, dynamic>{'detail': 'unauthorized'}, 401);
      });

      final Dio mainDio = Dio(BaseOptions(baseUrl: 'http://localhost:8000'))
        ..httpClientAdapter = adapter;
      final Dio refreshDio = Dio(BaseOptions(baseUrl: 'http://localhost:8000'))
        ..httpClientAdapter = adapter;

      mainDio.interceptors.add(
        AuthInterceptor(
          storage,
          refreshDio: refreshDio,
          onSessionExpired: () => expiredCallbacks++,
        ),
      );

      final List<Object?> results = await Future.wait(<Future<Object?>>[
        mainDio
            .get<dynamic>('/api/v1/dashboard')
            .then<Object?>((r) => r, onError: (Object e) => e),
        mainDio
            .get<dynamic>('/api/v1/tasks')
            .then<Object?>((r) => r, onError: (Object e) => e),
      ]);

      expect(results.every((r) => r is DioException), isTrue);
      expect(refreshCalls, 1);
      expect(expiredCallbacks, 1);
      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getRefreshToken(), isNull);
    });
  });
}
