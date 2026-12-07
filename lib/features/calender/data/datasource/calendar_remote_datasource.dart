import 'package:daymark_tracking/features/calender/data/model/calendar_day_detail_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_month_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_week_model.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';

abstract class CalendarRemoteDataSource {
  Future<CalendarMonthModel> getMonth(GetCalendarMonthParams params);
  Future<CalendarWeekModel> getWeek(GetCalendarWeekParams params);
  Future<CalendarDayDetailModel> getDay(GetCalendarDayParams params);
  Future<CalendarDaySummaryModel> markDayCompleted(
    ManualDayCompletionParams params,
  );
  Future<CalendarDaySummaryModel> undoManualCompletion(
    ManualDayCompletionParams params,
  );
}
