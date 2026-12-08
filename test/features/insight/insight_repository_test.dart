import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/config/app_config.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/features/insight/data/datasource/insight_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/insight/data/repository/insight_repository_impl.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_heatmap_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_overview_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_streaks_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_weekly_productivity_usecase.dart';

class _InMemoryTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> getAccessToken() async => 'insight-access-token';

  @override
  Future<String?> getRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {}
}

void main() {
  test('InsightRemoteDataSourceImpl, InsightRepositoryImpl, and UseCases handle success, empty, malformed, and error responses', () async {
    final Dio customDio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    final DioClient client = DioClient(
      config: const AppConfig(baseUrl: 'https://api.example.test'),
      tokenStorage: _InMemoryTokenStorage(),
      customDio: customDio,
    );

    final List<String> calls = <String>[];
    final List<Map<String, dynamic>> queries = <Map<String, dynamic>>[];
    String mode = 'success';

    customDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          calls.add('${options.method} ${options.path}');
          queries.add(Map<String, dynamic>.from(options.queryParameters));
          expect(
            options.headers['Authorization'],
            'Bearer insight-access-token',
          );

          if (mode == 'malformed') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: 'invalid-payload',
              ),
            );
            return;
          }
          if (mode == '401') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 401,
                  data: <String, dynamic>{
                    'message': 'Authentication required.',
                  },
                ),
              ),
            );
            return;
          }
          if (mode == '422') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 422,
                  data: <String, dynamic>{'message': 'Invalid date.'},
                ),
              ),
            );
            return;
          }
          if (mode == '429') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 429,
                  data: <String, dynamic>{'message': 'Rate limited.'},
                ),
              ),
            );
            return;
          }
          if (mode == 'timeout') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionTimeout,
              ),
            );
            return;
          }

          if (options.path == '/api/v1/productivity/overview') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'date': '2026-12-08',
                  'timezone': 'Asia/Kolkata',
                  'daily_eligible_tasks': 5,
                  'daily_completed_tasks': 4,
                  'daily_completion_percentage': 80,
                  'weekly_score': 82,
                  'monthly_score': 76,
                  'streaks': <String, dynamic>{
                    'current_streak': 3,
                    'longest_streak': 8,
                    'total_productive_days': 15,
                  },
                },
              ),
            );
            return;
          }

          if (options.path == '/api/v1/productivity/weekly') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'week_start': '2026-12-07',
                  'week_end': '2026-12-13',
                  'eligible_tasks': 10,
                  'completed_tasks': 8,
                  'completion_percentage': 80,
                  'previous_week_percentage': 70,
                  'delta_percentage': 10,
                  'days': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'date': '2026-12-07',
                      'day_label': 'Mon',
                      'eligible_tasks': 5,
                      'completed_tasks': 4,
                      'completion_percentage': 80,
                      'is_productive': true,
                    },
                  ],
                },
              ),
            );
            return;
          }

          if (options.path == '/api/v1/productivity/streaks') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'current_streak': 3,
                  'longest_streak': 8,
                  'total_productive_days': 15,
                },
              ),
            );
            return;
          }

          if (options.path == '/api/v1/productivity/heatmap') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: mode == 'empty_heatmap'
                    ? <dynamic>[]
                    : <Map<String, dynamic>>[
                        <String, dynamic>{
                          'date': '2026-12-08',
                          'eligible_tasks': 4,
                          'completed_tasks': 4,
                          'completion_percentage': 100,
                          'is_productive': true,
                        },
                      ],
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
                statusCode: 404,
              ),
            ),
          );
        },
      ),
    );

    final InsightRemoteDataSourceImpl dataSource = InsightRemoteDataSourceImpl(
      client,
    );
    final InsightRepositoryImpl repository = InsightRepositoryImpl(dataSource);
    final GetProductivityOverviewUseCase getOverview =
        GetProductivityOverviewUseCase(repository);
    final GetWeeklyProductivityUseCase getWeekly = GetWeeklyProductivityUseCase(
      repository,
    );
    final GetProductivityStreaksUseCase getStreaks =
        GetProductivityStreaksUseCase(repository);
    final GetProductivityHeatmapUseCase getHeatmap =
        GetProductivityHeatmapUseCase(repository);

    // Overview with date
    final Either<AppFailure, ProductivityOverviewEntity> overviewResult =
        await getOverview.execute(
          GetProductivityOverviewParams(date: DateTime(2026, 12, 8)),
        );
    expect(overviewResult.isRight(), isTrue);
    overviewResult.fold((_) => fail('Expected overview'), (
      ProductivityOverviewEntity entity,
    ) {
      expect(entity.weeklyScore, 82);
      expect(entity.streaks.currentStreak, 3);
    });
    expect(queries.last['date'], '2026-12-08');

    // Weekly without date
    final Either<AppFailure, WeeklyProductivityEntity> weeklyResult =
        await getWeekly.execute(const GetWeeklyProductivityParams());
    expect(weeklyResult.isRight(), isTrue);
    weeklyResult.fold((_) => fail('Expected weekly'), (
      WeeklyProductivityEntity entity,
    ) {
      expect(entity.days.single.dayLabel, 'Mon');
      expect(entity.deltaPercentage, 10);
    });
    expect(queries.last.containsKey('date'), isFalse);

    // Streaks
    final Either<AppFailure, StreakSummaryEntity> streaksResult =
        await getStreaks.execute();
    expect(streaksResult.isRight(), isTrue);
    streaksResult.fold((_) => fail('Expected streaks'), (
      StreakSummaryEntity entity,
    ) {
      expect(entity.longestStreak, 8);
    });

    // Heatmap with range
    final Either<AppFailure, List<HeatmapDayEntity>> heatmapResult =
        await getHeatmap.execute(
          GetProductivityHeatmapParams(
            startDate: DateTime(2026, 12, 1),
            endDate: DateTime(2026, 12, 8),
          ),
        );
    expect(heatmapResult.isRight(), isTrue);
    heatmapResult.fold((_) => fail('Expected heatmap'), (
      List<HeatmapDayEntity> list,
    ) {
      expect(list.single.completionPercentage, 100);
    });
    expect(queries.last['start_date'], '2026-12-01');
    expect(queries.last['end_date'], '2026-12-08');

    // Empty heatmap
    mode = 'empty_heatmap';
    final Either<AppFailure, List<HeatmapDayEntity>> emptyHeatmap =
        await getHeatmap.execute(const GetProductivityHeatmapParams());
    expect(emptyHeatmap.getOrElse(() => <HeatmapDayEntity>[]), isEmpty);

    // Invalid heatmap range fails in UseCase without network call
    final int callsBeforeInvalid = calls.length;
    final Either<AppFailure, List<HeatmapDayEntity>> invalidHeatmap =
        await getHeatmap.execute(
          GetProductivityHeatmapParams(
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 1),
          ),
        );
    expect(invalidHeatmap.isLeft(), isTrue);
    invalidHeatmap.fold(
      (AppFailure failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Expected validation failure'),
    );
    expect(calls.length, callsBeforeInvalid);

    // Malformed map and malformed heatmap list
    mode = 'malformed';
    final Either<AppFailure, ProductivityOverviewEntity> malformedOverview =
        await getOverview.execute(const GetProductivityOverviewParams());
    malformedOverview.fold(
      (AppFailure failure) => expect(failure, isA<ServerFailure>()),
      (_) => fail('Expected server failure'),
    );
    final Either<AppFailure, List<HeatmapDayEntity>> malformedHeatmap =
        await getHeatmap.execute(const GetProductivityHeatmapParams());
    malformedHeatmap.fold(
      (AppFailure failure) => expect(failure, isA<ServerFailure>()),
      (_) => fail('Expected server failure'),
    );

    // 401 -> SessionExpiredFailure
    mode = '401';
    (await getStreaks.execute()).fold(
      (AppFailure failure) => expect(failure, isA<SessionExpiredFailure>()),
      (_) => fail('Expected session expired'),
    );

    // 422 -> ValidationFailure
    mode = '422';
    (await getWeekly.execute(const GetWeeklyProductivityParams())).fold(
      (AppFailure failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Expected validation failure'),
    );

    // 429 -> RateLimitFailure
    mode = '429';
    (await getStreaks.execute()).fold(
      (AppFailure failure) => expect(failure, isA<RateLimitFailure>()),
      (_) => fail('Expected rate limit failure'),
    );

    // Timeout -> NetworkFailure
    mode = 'timeout';
    (await getOverview.execute(const GetProductivityOverviewParams())).fold(
      (AppFailure failure) => expect(failure, isA<NetworkFailure>()),
      (_) => fail('Expected network failure'),
    );

    expect(
      calls,
      containsAll(<String>[
        'GET /api/v1/productivity/overview',
        'GET /api/v1/productivity/weekly',
        'GET /api/v1/productivity/streaks',
        'GET /api/v1/productivity/heatmap',
      ]),
    );
  });
}
