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
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_cubit.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_state.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class _StubCalendarRepository implements CalendarRepository {
  Either<AppFailure, CalendarMonthEntity>? monthResult;
  Either<AppFailure, CalendarWeekEntity>? weekResult;
  Either<AppFailure, CalendarDayDetailEntity>? dayResult;
  Either<AppFailure, CalendarDaySummaryEntity>? markResult;
  Either<AppFailure, CalendarDaySummaryEntity>? undoResult;

  int getMonthCalls = 0;
  int getWeekCalls = 0;
  int getDayCalls = 0;
  int markCalls = 0;
  int undoCalls = 0;

  @override
  Future<Either<AppFailure, CalendarMonthEntity>> getMonth(
    GetCalendarMonthParams params,
  ) async {
    getMonthCalls++;
    return monthResult!;
  }

  @override
  Future<Either<AppFailure, CalendarWeekEntity>> getWeek(
    GetCalendarWeekParams params,
  ) async {
    getWeekCalls++;
    return weekResult!;
  }

  @override
  Future<Either<AppFailure, CalendarDayDetailEntity>> getDay(
    GetCalendarDayParams params,
  ) async {
    getDayCalls++;
    return dayResult!;
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> markDayCompleted(
    ManualDayCompletionParams params,
  ) async {
    markCalls++;
    return markResult!;
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> undoManualCompletion(
    ManualDayCompletionParams params,
  ) async {
    undoCalls++;
    return undoResult!;
  }
}

void main() {
  final DateTime today = DateTime(2026, 12, 7);

  CalendarDaySummaryEntity makeSummary({
    DateTime? date,
    CalendarDayState status = CalendarDayState.pending,
    bool manual = false,
    CalendarCompletionSource source = CalendarCompletionSource.none,
  }) {
    return CalendarDaySummaryEntity(
      date: date ?? today,
      status: status,
      completionPercentage: 50,
      totalTasks: 2,
      completedTasks: 1,
      pendingTasks: 1,
      overdueTasks: 0,
      isManuallyCompleted: manual,
      completionSource: source,
      isCurrentDay: true,
    );
  }

  CalendarCubit buildCubit(_StubCalendarRepository repo) {
    return CalendarCubit(
      GetCalendarMonthUseCase(repo),
      GetCalendarWeekUseCase(repo),
      GetCalendarDayUseCase(repo),
      MarkDayCompletedUseCase(repo),
      UndoManualCompletionUseCase(repo),
      initialNow: today,
    );
  }

  test(
    'loadInitial, switchView, selectDate, and navigation update state',
    () async {
      final _StubCalendarRepository repo = _StubCalendarRepository();
      final CalendarDaySummaryEntity summary = makeSummary();
      repo.monthResult = Right<AppFailure, CalendarMonthEntity>(
        CalendarMonthEntity(
          year: 2026,
          month: 12,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          days: <CalendarDaySummaryEntity>[summary],
        ),
      );
      repo.weekResult = Right<AppFailure, CalendarWeekEntity>(
        CalendarWeekEntity(
          weekStart: DateTime(2026, 12, 7),
          weekEnd: DateTime(2026, 12, 13),
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          days: <CalendarDaySummaryEntity>[summary],
        ),
      );
      repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: const <TaskEntity>[],
        ),
      );

      final CalendarCubit cubit = buildCubit(repo);
      await cubit.loadInitial();

      expect(cubit.state, isA<CalendarLoaded>());
      expect(cubit.state.viewMode, CalendarViewMode.month);
      expect(cubit.state.selectedDate, today);
      expect(repo.getMonthCalls, 1);
      expect(repo.getDayCalls, 1);

      await cubit.switchView(CalendarViewMode.week);
      expect(cubit.state.viewMode, CalendarViewMode.week);
      expect(repo.getWeekCalls, 1);

      await cubit.navigateWeek(1);
      expect(cubit.state.selectedDate, DateTime(2026, 12, 14));

      await cubit.switchView(CalendarViewMode.month);
      await cubit.navigateMonth(-1);
      expect(cubit.state.focusedMonth, DateTime(2026, 11, 1));

      await cubit.selectDate(DateTime(2026, 12, 8));
      expect(cubit.state.selectedDate, DateTime(2026, 12, 8));
      expect(cubit.state.focusedMonth, DateTime(2026, 12, 1));

      await cubit.close();
    },
  );

  test('markSelectedDayCompleted and undoSelectedDayCompletion emit feedback and handle errors', () async {
    final _StubCalendarRepository repo = _StubCalendarRepository();
    final CalendarDaySummaryEntity pendingSummary = makeSummary();
    final CalendarDaySummaryEntity manualSummary = makeSummary(
      status: CalendarDayState.completed,
      manual: true,
      source: CalendarCompletionSource.manual,
    );

    repo.monthResult = Right<AppFailure, CalendarMonthEntity>(
      CalendarMonthEntity(
        year: 2026,
        month: 12,
        timezone: 'Asia/Kolkata',
        currentLocalDate: today,
        days: <CalendarDaySummaryEntity>[pendingSummary],
      ),
    );
    repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
      CalendarDayDetailEntity(
        summary: pendingSummary,
        timezone: 'Asia/Kolkata',
        currentLocalDate: today,
        tasks: const <TaskEntity>[],
      ),
    );
    repo.markResult = Right<AppFailure, CalendarDaySummaryEntity>(
      manualSummary,
    );
    repo.undoResult = Right<AppFailure, CalendarDaySummaryEntity>(
      pendingSummary,
    );

    final CalendarCubit cubit = buildCubit(repo);
    await cubit.loadInitial();

    await cubit.markSelectedDayCompleted();
    expect(repo.markCalls, 1);
    expect(cubit.state, isA<CalendarLoaded>());
    expect(
      (cubit.state as CalendarLoaded).actionMessage,
      'Day marked as manually completed.',
    );

    await cubit.undoSelectedDayCompletion();
    expect(repo.undoCalls, 1);
    expect(cubit.state, isA<CalendarLoaded>());
    expect(
      (cubit.state as CalendarLoaded).actionMessage,
      'Manual completion removed.',
    );

    repo.markResult = const Left<AppFailure, CalendarDaySummaryEntity>(
      ValidationFailure('Future date cannot be manually completed.'),
    );
    await cubit.markSelectedDayCompleted();
    expect(cubit.state, isA<CalendarError>());
    expect(
      (cubit.state as CalendarError).failure.message,
      'Future date cannot be manually completed.',
    );

    await cubit.close();
  });
}
