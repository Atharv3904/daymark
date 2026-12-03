import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:daymark_tracking/features/dashboard/data/model/dashboard_model.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final DioClient _client;

  DashboardRemoteDataSourceImpl(this._client);

  static const String _dashboardPath = '/api/v1/dashboard';

  @override
  Future<DashboardModel> getDashboard(GetDashboardParams params) async {
    try {
      final Map<String, dynamic> query = params.toQueryParameters();
      final Response<dynamic> response = await _client.dio.get(
        _dashboardPath,
        queryParameters: query.isEmpty ? null : query,
      );
      final dynamic data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected dashboard response format.');
      }
      return DashboardModel.fromJson(data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }
}
