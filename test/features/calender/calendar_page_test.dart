import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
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
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_day_detail_view.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_day_state_badge.dart';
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

  testWidgets(
    'Month/Week cell tap selects date, highlights current vs selected independently, and renders empty state',
    (WidgetTester tester) async {
      final DateTime dec8 = DateTime(2026, 12, 8);
      final DateTime dec9 = DateTime(2026, 12, 9);
      final CalendarDaySummaryEntity todaySummary = makeSummary(
        status: CalendarDayState.completed,
        source: CalendarCompletionSource.automatic,
      );
      final CalendarDaySummaryEntity dec8Summary = CalendarDaySummaryEntity(
        date: dec8,
        status: CalendarDayState.pending,
        completionPercentage: 0,
        totalTasks: 1,
        completedTasks: 0,
        pendingTasks: 1,
        overdueTasks: 0,
        isManuallyCompleted: false,
        completionSource: CalendarCompletionSource.none,
        isCurrentDay: false,
      );
      final CalendarDaySummaryEntity dec9Summary = CalendarDaySummaryEntity(
        date: dec9,
        status: CalendarDayState.noScheduledTasks,
        completionPercentage: null,
        totalTasks: 0,
        completedTasks: 0,
        pendingTasks: 0,
        overdueTasks: 0,
        isManuallyCompleted: false,
        completionSource: CalendarCompletionSource.none,
        isCurrentDay: false,
      );

      final _WidgetFakeCalendarRepository repo = _WidgetFakeCalendarRepository(
        monthResult: Right<AppFailure, CalendarMonthEntity>(
          CalendarMonthEntity(
            year: 2026,
            month: 12,
            timezone: 'Asia/Kolkata',
            currentLocalDate: today,
            days: <CalendarDaySummaryEntity>[todaySummary, dec8Summary],
          ),
        ),
        weekResult: Right<AppFailure, CalendarWeekEntity>(
          CalendarWeekEntity(
            weekStart: DateTime(2026, 12, 7),
            weekEnd: DateTime(2026, 12, 13),
            timezone: 'Asia/Kolkata',
            currentLocalDate: today,
            days: <CalendarDaySummaryEntity>[
              todaySummary,
              dec8Summary,
              dec9Summary,
            ],
          ),
        ),
        dayResult: Right<AppFailure, CalendarDayDetailEntity>(
          CalendarDayDetailEntity(
            summary: todaySummary,
            timezone: 'Asia/Kolkata',
            currentLocalDate: today,
            tasks: const <TaskEntity>[],
          ),
        ),
        markResult: Right<AppFailure, CalendarDaySummaryEntity>(todaySummary),
        undoResult: Right<AppFailure, CalendarDaySummaryEntity>(todaySummary),
      );

      final CalendarCubit cubit = createCubit(repo);
      await cubit.loadInitial();
      await tester.pumpWidget(wrapWithCubit(cubit));
      await tester.pumpAndSettle();

      // Switch to dec8 via month cell tap -> current (dec7) and selected (dec8) differ
      repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: dec8Summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: const <TaskEntity>[],
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('calendar-month-day-2026-12-08')),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('2026-12-08'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2026-12-08'), findsOneWidget);
      expect(find.text('No scheduled tasks for this date.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('calendar-month-day-2026-12-07')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );

      // Verify independent borders for current (dec7) vs selected (dec8)
      final Container dec7Box = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(
                const ValueKey<String>('calendar-month-day-2026-12-07'),
              ),
              matching: find.byType(Container),
            )
            .first,
      );
      final Container dec8Box = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(
                const ValueKey<String>('calendar-month-day-2026-12-08'),
              ),
              matching: find.byType(Container),
            )
            .first,
      );
      final BoxDecoration dec7Dec = dec7Box.decoration! as BoxDecoration;
      final BoxDecoration dec8Dec = dec8Box.decoration! as BoxDecoration;
      expect(dec7Dec.border, isNot(equals(dec8Dec.border)));

      // Switch to Week view and tap dec9
      repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: dec9Summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: const <TaskEntity>[],
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Week'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('calendar-week-day-2026-12-09')),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('2026-12-09'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2026-12-09'), findsOneWidget);

      await cubit.close();
    },
  );

  testWidgets(
    'CalendarDayStateBadge renders all 5 states + manual, and CalendarDayDetailView enforces manual button rules & undo',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                CalendarDayStateBadge(
                  status: CalendarDayState.completed,
                  completionSource: CalendarCompletionSource.manual,
                ),
                CalendarDayStateBadge(
                  status: CalendarDayState.completed,
                  completionSource: CalendarCompletionSource.automatic,
                ),
                CalendarDayStateBadge(
                  status: CalendarDayState.partial,
                  completionSource: CalendarCompletionSource.none,
                ),
                CalendarDayStateBadge(
                  status: CalendarDayState.pending,
                  completionSource: CalendarCompletionSource.none,
                ),
                CalendarDayStateBadge(
                  status: CalendarDayState.missed,
                  completionSource: CalendarCompletionSource.none,
                ),
                CalendarDayStateBadge(
                  status: CalendarDayState.noScheduledTasks,
                  completionSource: CalendarCompletionSource.none,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Completed (Manual)'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Partial'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Missed'), findsOneWidget);
      expect(find.text('No Scheduled Tasks'), findsOneWidget);

      // Detail == null fallback
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CalendarDayDetailView(
              detail: null,
              selectedDate: today,
              currentLocalDate: today,
              isSubmitting: false,
              onMarkCompleted: () {},
              onUndoManualCompletion: () {},
            ),
          ),
        ),
      );
      expect(find.text('No details available for this date.'), findsOneWidget);

      // Future date disables manual completion button
      final DateTime futureDate = DateTime(2026, 12, 8);
      final CalendarDaySummaryEntity futureSummary = CalendarDaySummaryEntity(
        date: futureDate,
        status: CalendarDayState.pending,
        completionPercentage: 0,
        totalTasks: 1,
        completedTasks: 0,
        pendingTasks: 1,
        overdueTasks: 0,
        isManuallyCompleted: false,
        completionSource: CalendarCompletionSource.none,
        isCurrentDay: false,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CalendarDayDetailView(
                detail: CalendarDayDetailEntity(
                  summary: futureSummary,
                  timezone: 'Asia/Kolkata',
                  currentLocalDate: today,
                  tasks: const <TaskEntity>[],
                ),
                selectedDate: futureDate,
                currentLocalDate: today,
                isSubmitting: false,
                onMarkCompleted: () {},
                onUndoManualCompletion: () {},
              ),
            ),
          ),
        ),
      );
      final FilledButton futureBtn = tester.widget<FilledButton>(
        find.byKey(const ValueKey<String>('calendar-mark-manual-btn')),
      );
      expect(futureBtn.onPressed, isNull);

      // noScheduledTasks disables manual completion button even on current day
      final CalendarDaySummaryEntity emptyDaySummary = CalendarDaySummaryEntity(
        date: today,
        status: CalendarDayState.noScheduledTasks,
        completionPercentage: null,
        totalTasks: 0,
        completedTasks: 0,
        pendingTasks: 0,
        overdueTasks: 0,
        isManuallyCompleted: false,
        completionSource: CalendarCompletionSource.none,
        isCurrentDay: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CalendarDayDetailView(
                detail: CalendarDayDetailEntity(
                  summary: emptyDaySummary,
                  timezone: 'Asia/Kolkata',
                  currentLocalDate: today,
                  tasks: const <TaskEntity>[],
                ),
                selectedDate: today,
                currentLocalDate: today,
                isSubmitting: false,
                onMarkCompleted: () {},
                onUndoManualCompletion: () {},
              ),
            ),
          ),
        ),
      );
      final FilledButton emptyBtn = tester.widget<FilledButton>(
        find.byKey(const ValueKey<String>('calendar-mark-manual-btn')),
      );
      expect(emptyBtn.onPressed, isNull);

      // Manually completed day shows manualCompletionAt and undo button
      bool undoTapped = false;
      final CalendarDaySummaryEntity manualSummary = makeSummary(
        status: CalendarDayState.completed,
        manual: true,
        source: CalendarCompletionSource.manual,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CalendarDayDetailView(
                detail: CalendarDayDetailEntity(
                  summary: manualSummary,
                  timezone: 'Asia/Kolkata',
                  currentLocalDate: today,
                  tasks: const <TaskEntity>[],
                  manualCompletionAt: DateTime.utc(2026, 12, 7, 10, 0),
                ),
                selectedDate: today,
                currentLocalDate: today,
                isSubmitting: false,
                onMarkCompleted: () {},
                onUndoManualCompletion: () => undoTapped = true,
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('Manually completed at:'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('calendar-undo-manual-btn')),
      );
      expect(undoTapped, isTrue);
    },
  );

  testWidgets(
    'CalendarPage shows SnackBar without duplicate MaterialBanner on inline error',
    (WidgetTester tester) async {
      final CalendarDaySummaryEntity summary = makeSummary();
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
            tasks: const <TaskEntity>[],
          ),
        ),
        markResult: const Left<AppFailure, CalendarDaySummaryEntity>(
          ValidationFailure('Future date cannot be manually completed.'),
        ),
        undoResult: Right<AppFailure, CalendarDaySummaryEntity>(summary),
      );

      final CalendarCubit cubit = createCubit(repo);
      await cubit.loadInitial();
      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: GlobalSnackbar.messengerKey,
          home: BlocProvider<CalendarCubit>.value(
            value: cubit,
            child: const CalendarPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await cubit.markSelectedDayCompleted();
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.text('Future date cannot be manually completed.'),
        findsOneWidget,
      );
      expect(find.byType(MaterialBanner), findsNothing);

      await cubit.close();
    },
  );

  testWidgets(
    'CalendarPage distinguishes historyError vs tasksError and retries via CalendarCubit.refresh()',
    (WidgetTester tester) async {
      final CalendarDaySummaryEntity summary = makeSummary();
      final TaskEntity task = TaskEntity(
        id: 't-partial',
        userId: 'u1',
        title: 'Task visible without history',
        priority: TaskPriority.medium,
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
            summary: null,
            timezone: 'Asia/Kolkata',
            currentLocalDate: today,
            tasks: <TaskEntity>[task],
            historyError: const CalendarSectionErrorEntity(
              code: 'CALENDAR_HISTORY_UNAVAILABLE',
              message: 'History unavailable.',
            ),
          ),
        ),
        markResult: Right<AppFailure, CalendarDaySummaryEntity>(summary),
        undoResult: Right<AppFailure, CalendarDaySummaryEntity>(summary),
      );

      final CalendarCubit cubit = createCubit(repo);
      await cubit.loadInitial();
      await tester.pumpWidget(wrapWithCubit(cubit));
      await tester.pumpAndSettle();

      // History failed -> history error + retry visible, manual button hidden, tasks still visible
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('calendar-history-error')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const ValueKey<String>('calendar-history-error')),
        findsOneWidget,
      );
      expect(find.text('History unavailable.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('calendar-mark-manual-btn')),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.text('Task visible without history'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Task visible without history'), findsOneWidget);

      // Tap history retry -> transitions to tasksError with summary visible and NO empty-tasks text
      repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: const <TaskEntity>[],
          tasksError: const CalendarSectionErrorEntity(
            code: 'CALENDAR_TASKS_UNAVAILABLE',
            message: 'Tasks unavailable.',
          ),
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('calendar-history-retry-btn')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('calendar-history-retry-btn')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('calendar-history-error')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('calendar-mark-manual-btn')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('calendar-tasks-error')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const ValueKey<String>('calendar-tasks-error')),
        findsOneWidget,
      );
      expect(find.text('Tasks unavailable.'), findsOneWidget);
      expect(find.text('No scheduled tasks for this date.'), findsNothing);

      // Tap tasks retry -> recovers full day detail
      repo.dayResult = Right<AppFailure, CalendarDayDetailEntity>(
        CalendarDayDetailEntity(
          summary: summary,
          timezone: 'Asia/Kolkata',
          currentLocalDate: today,
          tasks: <TaskEntity>[task],
        ),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('calendar-tasks-retry-btn')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('calendar-tasks-retry-btn')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('calendar-tasks-error')),
        findsNothing,
      );
      expect(find.text('Task visible without history'), findsOneWidget);

      await cubit.close();
    },
  );
}
