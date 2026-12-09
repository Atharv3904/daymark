import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_categories_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_tasks_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_task_usecase.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';

class _StubCalendarRepository implements CalendarRepository {
  Either<AppFailure, CalendarMonthEntity>? monthResult;
  Either<AppFailure, CalendarWeekEntity>? weekResult;
  Either<AppFailure, CalendarDayDetailEntity>? dayResult;
  Either<AppFailure, CalendarDaySummaryEntity>? markResult;
  Either<AppFailure, CalendarDaySummaryEntity>? undoResult;

  Completer<Either<AppFailure, CalendarMonthEntity>>? monthCompleter;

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
    if (monthCompleter != null) {
      final Completer<Either<AppFailure, CalendarMonthEntity>> c =
          monthCompleter!;
      monthCompleter = null;
      return c.future;
    }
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

  test(
    'reset() clears state and goToToday() returns to currentLocalDate',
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
      await cubit.selectDate(DateTime(2026, 12, 15));
      expect(cubit.state.selectedDate, DateTime(2026, 12, 15));

      await cubit.goToToday();
      expect(cubit.state.selectedDate, today);

      cubit.reset();
      expect(cubit.state, isA<CalendarInitial>());
      expect(cubit.state.monthData, isNull);
      expect(cubit.state.dayDetail, isNull);

      await cubit.close();
    },
  );

  test('refresh() coalesces calls made during an in-flight operation', () async {
    final _StubCalendarRepository repo = _StubCalendarRepository();
    final CalendarDaySummaryEntity summary = makeSummary();
    final CalendarMonthEntity monthEntity = CalendarMonthEntity(
      year: 2026,
      month: 12,
      timezone: 'Asia/Kolkata',
      currentLocalDate: today,
      days: <CalendarDaySummaryEntity>[summary],
    );
    repo.monthResult = Right<AppFailure, CalendarMonthEntity>(monthEntity);
    repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
      CalendarDayDetailEntity(
        summary: summary,
        timezone: 'Asia/Kolkata',
        currentLocalDate: today,
        tasks: const <TaskEntity>[],
      ),
    );

    final Completer<Either<AppFailure, CalendarMonthEntity>> firstLoad =
        Completer<Either<AppFailure, CalendarMonthEntity>>();
    repo.monthCompleter = firstLoad;

    final CalendarCubit cubit = buildCubit(repo);
    final Future<void> initialFuture = cubit.loadInitial();

    // Two refreshes arrive while loadInitial() is still in flight.
    await cubit.refresh();
    await cubit.refresh();
    expect(repo.getMonthCalls, 1);

    firstLoad.complete(Right<AppFailure, CalendarMonthEntity>(monthEntity));
    await initialFuture;

    // Exactly one coalesced refresh executes after the in-flight load finishes.
    expect(repo.getMonthCalls, 2);
    expect(repo.getDayCalls, 2);
    expect(cubit.state, isA<CalendarLoaded>());

    await cubit.close();
  });

  testWidgets(
    'TaskCubit TaskActionSuccess triggers CalendarCubit.refresh() and failed mutation does not',
    (WidgetTester tester) async {
      final _StubCalendarRepository calRepo = _StubCalendarRepository();
      final CalendarDaySummaryEntity summary = makeSummary();
      calRepo.monthResult = Right<AppFailure, CalendarMonthEntity>(
        CalendarMonthEntity(
          year: 2026,
          month: 12,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          days: <CalendarDaySummaryEntity>[summary],
        ),
      );
      calRepo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: const <TaskEntity>[],
        ),
      );

      final _FakeTaskRepository taskRepo = _FakeTaskRepository();
      final CalendarCubit calendarCubit = buildCubit(calRepo);
      final TaskCubit taskCubit = TaskCubit(
        GetTasksUseCase(taskRepo),
        CreateTaskUseCase(taskRepo),
        UpdateTaskUseCase(taskRepo),
        DeleteTaskUseCase(taskRepo),
        GetCategoriesUseCase(taskRepo),
        CreateCategoryUseCase(taskRepo),
        UpdateCategoryUseCase(taskRepo),
        DeleteCategoryUseCase(taskRepo),
      );
      addTearDown(() async {
        await taskCubit.close();
        await calendarCubit.close();
      });

      await calendarCubit.loadInitial();
      await taskCubit.loadTasksAndCategories();
      expect(calRepo.getMonthCalls, 1);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocListener<TaskCubit, TaskState>(
            bloc: taskCubit,
            listenWhen: (TaskState prev, TaskState curr) =>
                curr is TaskActionSuccess && prev != curr,
            listener: (_, _) => calendarCubit.refresh(),
            child: const SizedBox.shrink(),
          ),
        ),
      );

      await taskCubit.createTask(const CreateTaskParams(title: 'New task'));
      await tester.pump();
      expect(calRepo.getMonthCalls, 2);

      taskRepo.failNextDelete = true;
      await taskCubit.deleteTask('t-1');
      await tester.pump();
      expect(calRepo.getMonthCalls, 2);
    },
  );
}

class _FakeTaskRepository implements TaskRepository {
  bool failNextDelete = false;

  @override
  Future<Either<AppFailure, CategoryEntity>> createCategory(
    CreateCategoryParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, TaskEntity>> createTask(
    CreateTaskParams params,
  ) async => Right<AppFailure, TaskEntity>(
    TaskEntity(
      id: 't-1',
      userId: 'u-1',
      title: params.title,
      priority: TaskPriority.medium,
      status: TaskStatus.pending,
      createdAt: DateTime(2026, 12, 7),
      updatedAt: DateTime(2026, 12, 7),
    ),
  );

  @override
  Future<Either<AppFailure, void>> deleteCategory(String categoryId) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> deleteTask(String taskId) async {
    if (failNextDelete) {
      return const Left<AppFailure, void>(ServerFailure('Delete failed'));
    }
    return const Right<AppFailure, void>(null);
  }

  @override
  Future<Either<AppFailure, List<CategoryEntity>>> getCategories() async =>
      const Right<AppFailure, List<CategoryEntity>>(<CategoryEntity>[]);

  @override
  Future<Either<AppFailure, TaskEntity>> getTaskById(String taskId) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, List<TaskEntity>>> getTasks(
    GetTasksParams params,
  ) async => const Right<AppFailure, List<TaskEntity>>(<TaskEntity>[]);

  @override
  Future<Either<AppFailure, CategoryEntity>> updateCategory(
    UpdateCategoryParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, TaskEntity>> updateTask(UpdateTaskParams params) =>
      throw UnimplementedError();
}
