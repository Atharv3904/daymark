import 'package:daymark_tracking/features/insight/data/model/heatmap_day_model.dart';
import 'package:daymark_tracking/features/insight/data/model/productivity_overview_model.dart';
import 'package:daymark_tracking/features/insight/data/model/streak_summary_model.dart';
import 'package:daymark_tracking/features/insight/data/model/weekly_productivity_model.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';

abstract class InsightRemoteDataSource {
  Future<ProductivityOverviewModel> getOverview(
    GetProductivityOverviewParams params,
  );

  Future<WeeklyProductivityModel> getWeekly(GetWeeklyProductivityParams params);

  Future<StreakSummaryModel> getStreaks();

  Future<List<HeatmapDayModel>> getHeatmap(GetProductivityHeatmapParams params);
}
