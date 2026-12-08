import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/features/insight/data/datasource/insight_remote_datasource.dart';
import 'package:daymark_tracking/features/insight/data/model/daily_productivity_point_model.dart';
import 'package:daymark_tracking/features/insight/data/model/heatmap_day_model.dart';
import 'package:daymark_tracking/features/insight/data/model/productivity_overview_model.dart';
import 'package:daymark_tracking/features/insight/data/model/streak_summary_model.dart';
import 'package:daymark_tracking/features/insight/data/model/weekly_productivity_model.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';

class InsightRemoteDataSourceImpl implements InsightRemoteDataSource {
  final DioClient _client;

  InsightRemoteDataSourceImpl(this._client);

  static const String _basePath = '/api/v1/productivity';

  @override
  Future<ProductivityOverviewModel> getOverview(
    GetProductivityOverviewParams params,
  ) async {
    try {
      final Map<String, dynamic> query = <String, dynamic>{
        if (params.date != null) 'date': formatInsightDateOnly(params.date!),
      };
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/overview',
        queryParameters: query.isEmpty ? null : query,
      );
      return ProductivityOverviewModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<WeeklyProductivityModel> getWeekly(
    GetWeeklyProductivityParams params,
  ) async {
    try {
      final Map<String, dynamic> query = <String, dynamic>{
        if (params.date != null) 'date': formatInsightDateOnly(params.date!),
      };
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/weekly',
        queryParameters: query.isEmpty ? null : query,
      );
      return WeeklyProductivityModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<StreakSummaryModel> getStreaks() async {
    try {
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/streaks',
      );
      return StreakSummaryModel.fromJson(_requireMap(response.data));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<List<HeatmapDayModel>> getHeatmap(
    GetProductivityHeatmapParams params,
  ) async {
    try {
      final Map<String, dynamic> query = <String, dynamic>{
        if (params.startDate != null)
          'start_date': formatInsightDateOnly(params.startDate!),
        if (params.endDate != null)
          'end_date': formatInsightDateOnly(params.endDate!),
      };
      final Response<dynamic> response = await _client.dio.get(
        '$_basePath/heatmap',
        queryParameters: query.isEmpty ? null : query,
      );
      final dynamic data = response.data;
      if (data is! List<dynamic>) {
        throw const ServerException(
          'Unexpected productivity heatmap response format.',
        );
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map(HeatmapDayModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Map<String, dynamic> _requireMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected productivity response format.');
    }
    return data;
  }
}
