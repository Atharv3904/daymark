import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/data/datasource/calendar_remote_datasource.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_day_detail_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_month_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_week_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  final CalendarRemoteDataSource _dataSource;

  CalendarRepositoryImpl(this._dataSource);

  @override
  Future<Either<AppFailure, CalendarMonthEntity>> getMonth(
    GetCalendarMonthParams params,
  ) async {
    try {
      final CalendarMonthModel model = await _dataSource.getMonth(params);
      return Right<AppFailure, CalendarMonthEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CalendarMonthEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, CalendarMonthEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, CalendarWeekEntity>> getWeek(
    GetCalendarWeekParams params,
  ) async {
    try {
      final CalendarWeekModel model = await _dataSource.getWeek(params);
      return Right<AppFailure, CalendarWeekEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CalendarWeekEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, CalendarWeekEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, CalendarDayDetailEntity>> getDay(
    GetCalendarDayParams params,
  ) async {
    try {
      final CalendarDayDetailModel model = await _dataSource.getDay(params);
      return Right<AppFailure, CalendarDayDetailEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CalendarDayDetailEntity>(
        _mapExceptionToFailure(e),
      );
    } catch (_) {
      return const Left<AppFailure, CalendarDayDetailEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> markDayCompleted(
    ManualDayCompletionParams params,
  ) async {
    try {
      final CalendarDaySummaryModel model = await _dataSource.markDayCompleted(
        params,
      );
      return Right<AppFailure, CalendarDaySummaryEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CalendarDaySummaryEntity>(
        _mapExceptionToFailure(e),
      );
    } catch (_) {
      return const Left<AppFailure, CalendarDaySummaryEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> undoManualCompletion(
    ManualDayCompletionParams params,
  ) async {
    try {
      final CalendarDaySummaryModel model = await _dataSource
          .undoManualCompletion(params);
      return Right<AppFailure, CalendarDaySummaryEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CalendarDaySummaryEntity>(
        _mapExceptionToFailure(e),
      );
    } catch (_) {
      return const Left<AppFailure, CalendarDaySummaryEntity>(ServerFailure());
    }
  }

  AppFailure _mapExceptionToFailure(AppException e) {
    if (e is NetworkException) {
      return const NetworkFailure();
    }
    if (e is UnauthorizedException) {
      return const SessionExpiredFailure();
    }
    if (e is ValidationException || e is ConflictException) {
      return ValidationFailure(e.message);
    }
    if (e is RateLimitException) {
      return const RateLimitFailure();
    }
    return ServerFailure(e.message);
  }
}
