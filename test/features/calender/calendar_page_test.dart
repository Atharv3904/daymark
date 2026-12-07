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
import 'package:daymark_tracking/features/calender/presentation/pages/calendar_page.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class _WidgetFakeCalendarRepository implements CalendarRepository {
  Either<AppFailure, CalendarMonthEntity> monthResult;
  Either<AppFailure, CalendarWeekEntity> weekResult;
  Either<AppFailure, CalendarDayDetailEntity> dayResult;
  Either<AppFailure, CalendarDaySummaryEntity> markResult;
  Either<AppFailure, CalendarDaySummaryEntity> undoResult;

  _WidgetFakeCalendarRepository({
    required this.monthResult,
    required this.weekResult,
    required this.dayResult,
    required this.markResult,
    required this.undoResult,
  });

  @override
  Future<Either<AppFailure, CalendarMonthEntity>> getMonth(
    GetCalendarMonthParams params,
  ) async => monthResult;

  @override
  Future<Either<AppFailure, CalendarWeekEntity>> getWeek(
    GetCalendarWeekParams params,
  ) async => weekResult;

  @override
  Future<Either<AppFailure, CalendarDayDetailEntity>> getDay(
    GetCalendarDayParams params,
  ) async => dayResult;

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> markDayCompleted(
    ManualDayCompletionParams params,
  ) async => markResult;

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> undoManualCompletion(
    ManualDayCompletionParams params,
  ) async => undoResult;
}

void main() {
  final DateTime today = DateTime(2026, 12, 7);

  CalendarDaySummaryEntity makeSummary({
    CalendarDayState status = CalendarDayState.partial,
    bool manual = false,
    CalendarCompletionSource source = CalendarCompletionSource.automatic,
  }) {
    return CalendarDaySummaryEntity(
      date: today,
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

  CalendarCubit createCubit(_WidgetFakeCalendarRepository repo) {
    return CalendarCubit(
      GetCalendarMonthUseCase(repo),
      GetCalendarWeekUseCase(repo),
      GetCalendarDayUseCase(repo),
      MarkDayCompletedUseCase(repo),
      UndoManualCompletionUseCase(repo),
      initialNow: today,
    );
  }

  Widget wrapWithCubit(CalendarCubit cubit) {
    return MaterialApp(
      home: BlocProvider<CalendarCubit>.value(
        value: cubit,
        child: const CalendarPage(),
      ),
    );
  }

  testWidgets('CalendarPage renders Month, Week, and Day views with details', (
    WidgetTester tester,
  ) async {
    final CalendarDaySummaryEntity summary = makeSummary();
    final TaskEntity task = TaskEntity(
      id: 't1',
      userId: 'u1',
      title: 'Review Calendar Spec',
      priority: TaskPriority.high,
      status: TaskStatus.pending,
      createdAt: today,
      updatedAt: today,
    );
    final _WidgetFakeCalendarRepository repo = _WidgetFakeCalendarRepository(
      monthResult: Right<AppFailure, CalendarMonthEntity>(
        CalendarMonthEntity(
          year: 2026,
          month: 12,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          days: <CalendarDaySummaryEntity>[summary],
        ),
      ),
      weekResult: Right<AppFailure, CalendarWeekEntity>(
        CalendarWeekEntity(
          weekStart: DateTime(2026, 12, 7),
          weekEnd: DateTime(2026, 12, 13),
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          days: <CalendarDaySummaryEntity>[summary],
        ),
      ),
      dayResult: Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: <TaskEntity>[task],
        ),
      ),
      markResult: Right<AppFailure, CalendarDaySummaryEntity>(
        makeSummary(
          status: CalendarDayState.completed,
          manual: true,
          source: CalendarCompletionSource.manual,
        ),
      ),
      undoResult: Right<AppFailure, CalendarDaySummaryEntity>(summary),
    );

    final CalendarCubit cubit = createCubit(repo);
    await cubit.loadInitial();
    await tester.pumpWidget(wrapWithCubit(cubit));
    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Review Calendar Spec'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Review Calendar Spec'), findsOneWidget);
    expect(find.text('Partial'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('calendar-mark-manual-btn')),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Week'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('calendar-week-day-2026-12-07')),
      findsOneWidget,
    );

    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.text('Scheduled Tasks'), findsOneWidget);

    await cubit.close();
  });

  testWidgets('CalendarPage shows error state and retries on tap', (
    WidgetTester tester,
  ) async {
    final CalendarDaySummaryEntity summary = makeSummary();
    final _WidgetFakeCalendarRepository repo = _WidgetFakeCalendarRepository(
      monthResult: const Left<AppFailure, CalendarMonthEntity>(
        NetworkFailure('No internet connection'),
      ),
      weekResult: Right<AppFailure, CalendarWeekEntity>(
        CalendarWeekEntity(
          weekStart: DateTime(2026, 12, 7),
          weekEnd: DateTime(2026, 12, 13),
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          days: <CalendarDaySummaryEntity>[summary],
        ),
      ),
      dayResult: Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: const <TaskEntity>[],
        ),
      ),
      markResult: Right<AppFailure, CalendarDaySummaryEntity>(summary),
      undoResult: Right<AppFailure, CalendarDaySummaryEntity>(summary),
    );

    final CalendarCubit cubit = createCubit(repo);
    await cubit.loadInitial();
    await tester.pumpWidget(wrapWithCubit(cubit));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('calendar-retry-btn')),
      findsOneWidget,
    );

    repo.monthResult = Right<AppFailure, CalendarMonthEntity>(
      CalendarMonthEntity(
        year: 2026,
        month: 12,
        timezone: 'Asia/Kolkata',
        currentLocalDate: today,
        days: <CalendarDaySummaryEntity>[summary],
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('calendar-retry-btn')));
    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    await cubit.close();
  });
}
