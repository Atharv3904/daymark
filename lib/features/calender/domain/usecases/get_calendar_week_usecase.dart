import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';

class GetCalendarWeekUseCase {
  final CalendarRepository _repository;

  const GetCalendarWeekUseCase(this._repository);

  Future<Either<AppFailure, CalendarWeekEntity>> execute(
    GetCalendarWeekParams params,
  ) {
    return _repository.getWeek(params);
  }
}
