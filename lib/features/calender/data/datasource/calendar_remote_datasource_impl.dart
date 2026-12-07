import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/features/calender/data/datasource/calendar_remote_datasource.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_day_detail_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_month_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_week_model.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';

class CalendarRemoteDataSourceImpl implements CalendarRemoteDataSource {
  final DioClient _client;

  CalendarRemoteDataSourceImpl(this._client);

  static const String _basePath = '/api/v1/calendar';

  @override
  Future<CalendarMonthModel> getMonth(GetCalendarMonthParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/month',
        queryParameters: <String, dynamic>{
          'year': params.year,
          'month': params.month,
        },
      );
      return CalendarMonthModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<CalendarWeekModel> getWeek(GetCalendarWeekParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/week',
        queryParameters: <String, dynamic>{
          'date': formatCalendarDateOnly(params.date),
        },
      );
      return CalendarWeekModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<CalendarDayDetailModel> getDay(GetCalendarDayParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/day',
        queryParameters: <String, dynamic>{
          'date': formatCalendarDateOnly(params.date),
        },
      );
      return CalendarDayDetailModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<CalendarDaySummaryModel> markDayCompleted(
    ManualDayCompletionParams params,
  ) async {
    try {
      final String dateStr = formatCalendarDateOnly(params.date);
      final Response<dynamic> response = await _client.dio.put(
        '$_basePath/days/$dateStr/manual-completion',
      );
      return CalendarDaySummaryModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<CalendarDaySummaryModel> undoManualCompletion(
    ManualDayCompletionParams params,
  ) async {
    try {
      final String dateStr = formatCalendarDateOnly(params.date);
      final Response<dynamic> response = await _client.dio.delete(
        '$_basePath/days/$dateStr/manual-completion',
      );
      return CalendarDaySummaryModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Map<String, dynamic> _requireMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected calendar response format.');
    }
    return data;
  }
}
