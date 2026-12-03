import 'package:daymark_tracking/features/dashboard/data/model/dashboard_model.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardModel> getDashboard(GetDashboardParams params);
}
