import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';

abstract class CalendarRepository {
  Future<Either<AppFailure, CalendarMonthEntity>> getMonth(
    GetCalendarMonthParams params,
  );
  Future<Either<AppFailure, CalendarWeekEntity>> getWeek(
    GetCalendarWeekParams params,
  );
  Future<Either<AppFailure, CalendarDayDetailEntity>> getDay(
    GetCalendarDayParams params,
  );
  Future<Either<AppFailure, CalendarDaySummaryEntity>> markDayCompleted(
    ManualDayCompletionParams params,
  );
  Future<Either<AppFailure, CalendarDaySummaryEntity>> undoManualCompletion(
    ManualDayCompletionParams params,
  );
}
