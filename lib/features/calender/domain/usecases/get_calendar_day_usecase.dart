import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';

class GetCalendarDayUseCase {
  final CalendarRepository _repository;

  const GetCalendarDayUseCase(this._repository);

  Future<Either<AppFailure, CalendarDayDetailEntity>> execute(
    GetCalendarDayParams params,
  ) {
    return _repository.getDay(params);
  }
}
