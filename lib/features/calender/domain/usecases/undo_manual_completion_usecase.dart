import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';

class UndoManualCompletionUseCase {
  final CalendarRepository _repository;

  const UndoManualCompletionUseCase(this._repository);

  Future<Either<AppFailure, CalendarDaySummaryEntity>> execute(
    ManualDayCompletionParams params,
  ) {
    return _repository.undoManualCompletion(params);
  }
}
