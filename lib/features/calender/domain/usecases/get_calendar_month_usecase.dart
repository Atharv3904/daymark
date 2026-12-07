import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';

class GetCalendarMonthUseCase {
  final CalendarRepository _repository;

  const GetCalendarMonthUseCase(this._repository);

  Future<Either<AppFailure, CalendarMonthEntity>> execute(
    GetCalendarMonthParams params,
  ) {
    final String? validationError = params.validate();
    if (validationError != null) {
      return Future<Either<AppFailure, CalendarMonthEntity>>.value(
        Left<AppFailure, CalendarMonthEntity>(
          ValidationFailure(validationError),
        ),
      );
    }
    return _repository.getMonth(params);
  }
}
