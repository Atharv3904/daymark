import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_day_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_month_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_week_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/mark_day_completed_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/undo_manual_completion_usecase.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class _FakeCalendarRepository implements CalendarRepository {
  int getMonthCalls = 0;
  int getWeekCalls = 0;
  int getDayCalls = 0;
  int markDayCompletedCalls = 0;
  int undoManualCompletionCalls = 0;

  GetCalendarMonthParams? lastMonthParams;
  GetCalendarWeekParams? lastWeekParams;
  GetCalendarDayParams? lastDayParams;
  ManualDayCompletionParams? lastMarkParams;
  ManualDayCompletionParams? lastUndoParams;

  Either<AppFailure, CalendarMonthEntity>? monthResult;
  Either<AppFailure, CalendarWeekEntity>? weekResult;
  Either<AppFailure, CalendarDayDetailEntity>? dayResult;
  Either<AppFailure, CalendarDaySummaryEntity>? markResult;
  Either<AppFailure, CalendarDaySummaryEntity>? undoResult;

  @override
  Future<Either<AppFailure, CalendarMonthEntity>> getMonth(
    GetCalendarMonthParams params,
  ) async {
    getMonthCalls++;
    lastMonthParams = params;
    return monthResult!;
  }

  @override
  Future<Either<AppFailure, CalendarWeekEntity>> getWeek(
    GetCalendarWeekParams params,
  ) async {
    getWeekCalls++;
    lastWeekParams = params;
    return weekResult!;
  }

  @override
  Future<Either<AppFailure, CalendarDayDetailEntity>> getDay(
    GetCalendarDayParams params,
  ) async {
    getDayCalls++;
    lastDayParams = params;
    return dayResult!;
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> markDayCompleted(
    ManualDayCompletionParams params,
  ) async {
    markDayCompletedCalls++;
    lastMarkParams = params;
    return markResult!;
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> undoManualCompletion(
    ManualDayCompletionParams params,
  ) async {
    undoManualCompletionCalls++;
    lastUndoParams = params;
    return undoResult!;
  }
}

void main() {
  final DateTime sampleDate = DateTime(2026, 12, 7);
  final CalendarDaySummaryEntity sampleSummary = CalendarDaySummaryEntity(
    date: sampleDate,
    status: CalendarDayState.completed,
    completionPercentage: 100,
    totalTasks: 2,
    completedTasks: 2,
    pendingTasks: 0,
    overdueTasks: 0,
    isManuallyCompleted: false,
    completionSource: CalendarCompletionSource.automatic,
    isCurrentDay: true,
  );

  group('Calendar Params', () {
    test('GetCalendarMonthParams validates month and year boundaries', () {
      expect(
        const GetCalendarMonthParams(year: 1970, month: 1).validate(),
        isNull,
      );
      expect(
        const GetCalendarMonthParams(year: 2100, month: 12).validate(),
        isNull,
      );

      expect(
        const GetCalendarMonthParams(year: 2026, month: 0).validate(),
        'Month must be between 1 and 12.',
      );
      expect(
        const GetCalendarMonthParams(year: 2026, month: 13).validate(),
        'Month must be between 1 and 12.',
      );
      expect(
        const GetCalendarMonthParams(year: 2026, month: -1).validate(),
        'Month must be between 1 and 12.',
      );

      expect(
        const GetCalendarMonthParams(year: 1969, month: 6).validate(),
        'Year must be between 1970 and 2100.',
      );
      expect(
        const GetCalendarMonthParams(year: 2101, month: 6).validate(),
        'Year must be between 1970 and 2100.',
      );
    });

    test('Params support value equality via Equatable', () {
      expect(
        const GetCalendarMonthParams(year: 2026, month: 12),
        equals(const GetCalendarMonthParams(year: 2026, month: 12)),
      );
      expect(
        const GetCalendarMonthParams(year: 2026, month: 12),
        isNot(equals(const GetCalendarMonthParams(year: 2026, month: 11))),
      );

      expect(
        GetCalendarWeekParams(date: sampleDate),
        equals(GetCalendarWeekParams(date: DateTime(2026, 12, 7))),
      );
      expect(
        GetCalendarDayParams(date: sampleDate),
        equals(GetCalendarDayParams(date: DateTime(2026, 12, 7))),
      );
      expect(
        ManualDayCompletionParams(date: sampleDate),
        equals(ManualDayCompletionParams(date: DateTime(2026, 12, 7))),
      );
    });
  });

  group('Calendar UseCases', () {
    test('GetCalendarMonthUseCase returns ValidationFailure without calling repository on invalid params', () async {
      final _FakeCalendarRepository repository = _FakeCalendarRepository();
      final GetCalendarMonthUseCase useCase = GetCalendarMonthUseCase(
        repository,
      );

      final Either<AppFailure, CalendarMonthEntity> badMonth = await useCase
          .execute(const GetCalendarMonthParams(year: 2026, month: 13));
      expect(badMonth.isLeft(), isTrue);
      badMonth.fold(
        (AppFailure failure) => expect(
          failure,
          const ValidationFailure('Month must be between 1 and 12.'),
        ),
        (_) => fail('Expected ValidationFailure'),
      );

      final Either<AppFailure, CalendarMonthEntity> badYear = await useCase
          .execute(const GetCalendarMonthParams(year: 1969, month: 1));
      expect(badYear.isLeft(), isTrue);
      badYear.fold(
        (AppFailure failure) => expect(
          failure,
          const ValidationFailure('Year must be between 1970 and 2100.'),
        ),
        (_) => fail('Expected ValidationFailure'),
      );

      expect(repository.getMonthCalls, 0);
    });

    test(
      'GetCalendarMonthUseCase forwards valid calls and repository responses',
      () async {
        final _FakeCalendarRepository repository = _FakeCalendarRepository();
        final CalendarMonthEntity entity = CalendarMonthEntity(
          year: 2026,
          month: 12,
          timezone: 'UTC',
          currentLocalDate: sampleDate,
          days: <CalendarDaySummaryEntity>[sampleSummary],
        );
        repository.monthResult = Right<AppFailure, CalendarMonthEntity>(entity);

        final GetCalendarMonthUseCase useCase = GetCalendarMonthUseCase(
          repository,
        );
        const GetCalendarMonthParams params = GetCalendarMonthParams(
          year: 2026,
          month: 12,
        );

        final Either<AppFailure, CalendarMonthEntity> result = await useCase
            .execute(params);

        expect(repository.getMonthCalls, 1);
        expect(repository.lastMonthParams, params);
        expect(result, Right<AppFailure, CalendarMonthEntity>(entity));
      },
    );

    test('GetCalendarWeekUseCase delegates to repository for both success and failure', () async {
      final _FakeCalendarRepository repository = _FakeCalendarRepository();
      final CalendarWeekEntity weekEntity = CalendarWeekEntity(
        weekStart: DateTime(2026, 12, 7),
        weekEnd: DateTime(2026, 12, 13),
        timezone: 'UTC',
        currentLocalDate: sampleDate,
        days: <CalendarDaySummaryEntity>[sampleSummary],
      );
      repository.weekResult = Right<AppFailure, CalendarWeekEntity>(weekEntity);

      final GetCalendarWeekUseCase useCase = GetCalendarWeekUseCase(repository);
      final GetCalendarWeekParams params = GetCalendarWeekParams(
        date: sampleDate,
      );

      final Either<AppFailure, CalendarWeekEntity> success = await useCase
          .execute(params);
      expect(repository.getWeekCalls, 1);
      expect(repository.lastWeekParams, params);
      expect(success, Right<AppFailure, CalendarWeekEntity>(weekEntity));

      const AppFailure failure = ServerFailure('Server error');
      repository.weekResult = const Left<AppFailure, CalendarWeekEntity>(
        failure,
      );
      final Either<AppFailure, CalendarWeekEntity> error = await useCase
          .execute(params);
      expect(repository.getWeekCalls, 2);
      expect(error, const Left<AppFailure, CalendarWeekEntity>(failure));
    });

    test('GetCalendarDayUseCase delegates to repository for both success and failure', () async {
      final _FakeCalendarRepository repository = _FakeCalendarRepository();
      final CalendarDayDetailEntity detailEntity = CalendarDayDetailEntity(
        summary: sampleSummary,
        timezone: 'UTC',
        currentLocalDate: sampleDate,
        tasks: const <TaskEntity>[],
        manualCompletionAt: null,
      );
      repository.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        detailEntity,
      );

      final GetCalendarDayUseCase useCase = GetCalendarDayUseCase(repository);
      final GetCalendarDayParams params = GetCalendarDayParams(
        date: sampleDate,
      );

      final Either<AppFailure, CalendarDayDetailEntity> success = await useCase
          .execute(params);
      expect(repository.getDayCalls, 1);
      expect(repository.lastDayParams, params);
      expect(success, Right<AppFailure, CalendarDayDetailEntity>(detailEntity));

      const AppFailure failure = NetworkFailure('Offline');
      repository.dayResult = const Left<AppFailure, CalendarDayDetailEntity>(
        failure,
      );
      final Either<AppFailure, CalendarDayDetailEntity> error = await useCase
          .execute(params);
      expect(repository.getDayCalls, 2);
      expect(error, const Left<AppFailure, CalendarDayDetailEntity>(failure));
    });

    test('MarkDayCompletedUseCase and UndoManualCompletionUseCase delegate to repository', () async {
      final _FakeCalendarRepository repository = _FakeCalendarRepository();
      final CalendarDaySummaryEntity manualSummary = CalendarDaySummaryEntity(
        date: sampleDate,
        status: CalendarDayState.completed,
        completionPercentage: 50,
        totalTasks: 2,
        completedTasks: 1,
        pendingTasks: 1,
        overdueTasks: 0,
        isManuallyCompleted: true,
        completionSource: CalendarCompletionSource.manual,
        isCurrentDay: true,
      );
      repository.markResult = Right<AppFailure, CalendarDaySummaryEntity>(
        manualSummary,
      );
      repository.undoResult = Right<AppFailure, CalendarDaySummaryEntity>(
        sampleSummary,
      );

      final MarkDayCompletedUseCase markUseCase = MarkDayCompletedUseCase(
        repository,
      );
      final UndoManualCompletionUseCase undoUseCase =
          UndoManualCompletionUseCase(repository);
      final ManualDayCompletionParams params = ManualDayCompletionParams(
        date: sampleDate,
      );

      final Either<AppFailure, CalendarDaySummaryEntity> markResult =
          await markUseCase.execute(params);
      expect(repository.markDayCompletedCalls, 1);
      expect(repository.lastMarkParams, params);
      expect(
        markResult,
        Right<AppFailure, CalendarDaySummaryEntity>(manualSummary),
      );

      final Either<AppFailure, CalendarDaySummaryEntity> undoResult =
          await undoUseCase.execute(params);
      expect(repository.undoManualCompletionCalls, 1);
      expect(repository.lastUndoParams, params);
      expect(
        undoResult,
        Right<AppFailure, CalendarDaySummaryEntity>(sampleSummary),
      );
    });
  });
}
