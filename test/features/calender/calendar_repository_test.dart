import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/config/app_config.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/features/calender/data/datasource/calendar_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/calender/data/repository/calendar_repository_impl.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_day_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_month_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_week_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/mark_day_completed_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/undo_manual_completion_usecase.dart';

class _InMemoryTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> getAccessToken() async => 'cal-access-token';

  @override
  Future<String?> getRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {}
}

Map<String, dynamic> _dayJson({
  String status = 'completed',
  bool manual = false,
  String source = 'automatic',
}) => <String, dynamic>{
  'date': '2026-12-07',
  'status': status,
  'completion_percentage': 100,
  'total_tasks': 1,
  'completed_tasks': 1,
  'pending_tasks': 0,
  'overdue_tasks': 0,
  'is_manually_completed': manual,
  'completion_source': source,
  'is_current_day': true,
};

void main() {
  test('CalendarRemoteDataSourceImpl, CalendarRepositoryImpl, and UseCases handle success, empty, malformed, and error responses', () async {
    final Dio customDio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    final DioClient client = DioClient(
      config: const AppConfig(baseUrl: 'https://api.example.test'),
      tokenStorage: _InMemoryTokenStorage(),
      customDio: customDio,
    );

    final List<String> calls = <String>[];
    String mode = 'success';

    customDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          calls.add('${options.method} ${options.path}');
          expect(options.headers['Authorization'], 'Bearer cal-access-token');

          if (mode == 'malformed') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: 'not-a-map',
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
                  data: <String, dynamic>{
                    'message': 'Future date cannot be manually completed.',
                  },
                ),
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
          if (mode == 'timeout') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionTimeout,
              ),
            );
            return;
          }

          if (options.path == '/api/v1/calendar/month') {
            expect(options.queryParameters['year'], 2026);
            expect(options.queryParameters['month'], 12);
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'year': 2026,
                  'month': 12,
                  'timezone': 'Asia/Kolkata',
                  'current_local_date': '2026-12-07',
                  'days': <Map<String, dynamic>>[_dayJson()],
                },
              ),
            );
            return;
          }
          if (options.path == '/api/v1/calendar/week') {
            expect(options.queryParameters['date'], '2026-12-07');
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'week_start': '2026-12-07',
                  'week_end': '2026-12-13',
                  'timezone': 'Asia/Kolkata',
                  'current_local_date': '2026-12-07',
                  'days': const <Map<String, dynamic>>[],
                },
              ),
            );
            return;
          }
          if (options.path == '/api/v1/calendar/day') {
            expect(options.queryParameters['date'], '2026-12-07');
            if (mode == 'partial_history_error') {
              handler.resolve(
                Response<dynamic>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'summary': null,
                    'timezone': 'Asia/Kolkata',
                    'current_local_date': '2026-12-07',
                    'tasks': const <Map<String, dynamic>>[],
                    'manual_completion_at': null,
                    'history_error': <String, dynamic>{
                      'code': 'CALENDAR_HISTORY_UNAVAILABLE',
                      'message': 'History unavailable.',
                    },
                    'tasks_error': null,
                  },
                ),
              );
              return;
            }
            if (mode == 'partial_tasks_error') {
              handler.resolve(
                Response<dynamic>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'summary': _dayJson(),
                    'timezone': 'Asia/Kolkata',
                    'current_local_date': '2026-12-07',
                    'tasks': const <Map<String, dynamic>>[],
                    'manual_completion_at': null,
                    'history_error': null,
                    'tasks_error': <String, dynamic>{
                      'code': 'CALENDAR_TASKS_UNAVAILABLE',
                      'message': 'Tasks unavailable.',
                    },
                  },
                ),
              );
              return;
            }
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'summary': _dayJson(),
                  'timezone': 'Asia/Kolkata',
                  'current_local_date': '2026-12-07',
                  'tasks': const <Map<String, dynamic>>[],
                  'manual_completion_at': null,
                },
              ),
            );
            return;
          }
          if (options.path ==
                  '/api/v1/calendar/days/2026-12-07/manual-completion' &&
              options.method == 'PUT') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: _dayJson(manual: true, source: 'manual'),
              ),
            );
            return;
          }
          if (options.path ==
                  '/api/v1/calendar/days/2026-12-07/manual-completion' &&
              options.method == 'DELETE') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: _dayJson(
                  status: 'pending',
                  manual: false,
                  source: 'none',
                ),
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );

    final CalendarRemoteDataSourceImpl dataSource =
        CalendarRemoteDataSourceImpl(client);
    final CalendarRepositoryImpl repository = CalendarRepositoryImpl(
      dataSource,
    );

    final GetCalendarMonthUseCase getMonth = GetCalendarMonthUseCase(
      repository,
    );
    final GetCalendarWeekUseCase getWeek = GetCalendarWeekUseCase(repository);
    final GetCalendarDayUseCase getDay = GetCalendarDayUseCase(repository);
    final MarkDayCompletedUseCase markDay = MarkDayCompletedUseCase(repository);
    final UndoManualCompletionUseCase undoDay = UndoManualCompletionUseCase(
      repository,
    );

    // Invalid month short-circuits without hitting API
    final invalidMonth = await getMonth.execute(
      const GetCalendarMonthParams(year: 2026, month: 13),
    );
    expect(invalidMonth.isLeft(), isTrue);
    expect(calls, isEmpty);

    // Success & empty scenarios
    final monthRes = await getMonth.execute(
      const GetCalendarMonthParams(year: 2026, month: 12),
    );
    expect(monthRes, isA<Right<AppFailure, CalendarMonthEntity>>());

    final weekRes = await getWeek.execute(
      GetCalendarWeekParams(date: DateTime(2026, 12, 7)),
    );
    expect(weekRes.getOrElse(() => throw StateError('fail')).days, isEmpty);

    final dayRes = await getDay.execute(
      GetCalendarDayParams(date: DateTime(2026, 12, 7)),
    );
    expect(dayRes, isA<Right<AppFailure, CalendarDayDetailEntity>>());

    final markRes = await markDay.execute(
      ManualDayCompletionParams(date: DateTime(2026, 12, 7)),
    );
    expect(
      markRes.getOrElse(() => throw StateError('fail')).completionSource,
      CalendarCompletionSource.manual,
    );

    final undoRes = await undoDay.execute(
      ManualDayCompletionParams(date: DateTime(2026, 12, 7)),
    );
    expect(
      undoRes.getOrElse(() => throw StateError('fail')).isManuallyCompleted,
      isFalse,
    );

    // Malformed, 422, 401, timeout error mappings
    mode = 'malformed';
    final malformed = await getDay.execute(
      GetCalendarDayParams(date: DateTime(2026, 12, 7)),
    );
    expect(
      malformed,
      const Left<AppFailure, CalendarDayDetailEntity>(
        ServerFailure('Unexpected calendar response format.'),
      ),
    );

    mode = '422';
    final validationErr = await markDay.execute(
      ManualDayCompletionParams(date: DateTime(2026, 12, 8)),
    );
    expect(
      validationErr,
      const Left<AppFailure, CalendarDaySummaryEntity>(
        ValidationFailure('Future date cannot be manually completed.'),
      ),
    );

    mode = '401';
    final authErr = await getWeek.execute(
      GetCalendarWeekParams(date: DateTime(2026, 12, 7)),
    );
    expect(
      authErr,
      const Left<AppFailure, CalendarWeekEntity>(SessionExpiredFailure()),
    );

    mode = 'timeout';
    final netErr = await getMonth.execute(
      const GetCalendarMonthParams(year: 2026, month: 12),
    );
    expect(
      netErr,
      const Left<AppFailure, CalendarMonthEntity>(NetworkFailure()),
    );

    mode = 'partial_history_error';
    final partialHist = await getDay.execute(
      GetCalendarDayParams(date: DateTime(2026, 12, 7)),
    );
    final CalendarDayDetailEntity partialHistEntity = partialHist.getOrElse(
      () => throw StateError('fail'),
    );
    expect(partialHistEntity.summary, isNull);
    expect(
      partialHistEntity.historyError?.code,
      'CALENDAR_HISTORY_UNAVAILABLE',
    );
    expect(partialHistEntity.tasksError, isNull);

    mode = 'partial_tasks_error';
    final partialTasks = await getDay.execute(
      GetCalendarDayParams(date: DateTime(2026, 12, 7)),
    );
    final CalendarDayDetailEntity partialTasksEntity = partialTasks.getOrElse(
      () => throw StateError('fail'),
    );
    expect(partialTasksEntity.summary, isNotNull);
    expect(partialTasksEntity.historyError, isNull);
    expect(partialTasksEntity.tasksError?.code, 'CALENDAR_TASKS_UNAVAILABLE');
  });
}
