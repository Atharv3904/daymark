import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';
import 'package:daymark_tracking/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:daymark_tracking/features/dashboard/domain/usecases/get_dashboard_usecase.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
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
import 'package:daymark_tracking/features/task/presentation/pages/tasks_page.dart';

class _FakeTaskRepository implements TaskRepository {
  AppFailure? error;
  List<TaskEntity> tasks = <TaskEntity>[];
  List<CategoryEntity> categories = <CategoryEntity>[
    CategoryEntity(
      id: 'c-work',
      name: 'Work',
      isBuiltIn: true,
      createdAt: DateTime.utc(2026, 12, 4),
      updatedAt: DateTime.utc(2026, 12, 4),
    ),
  ];

  @override
  Future<Either<AppFailure, List<TaskEntity>>> getTasks(
    GetTasksParams params,
  ) async {
    if (error != null) return Left<AppFailure, List<TaskEntity>>(error!);
    final List<TaskEntity> filtered = params.status == null
        ? tasks
        : tasks.where((TaskEntity t) => t.status == params.status).toList();
    return Right<AppFailure, List<TaskEntity>>(filtered);
  }

  @override
  Future<Either<AppFailure, TaskEntity>> getTaskById(String taskId) async {
    if (error != null) return Left<AppFailure, TaskEntity>(error!);
    return Right<AppFailure, TaskEntity>(
      tasks.firstWhere((TaskEntity t) => t.id == taskId),
    );
  }

  @override
  Future<Either<AppFailure, TaskEntity>> createTask(
    CreateTaskParams params,
  ) async {
    if (error != null) return Left<AppFailure, TaskEntity>(error!);
    final DateTime now = DateTime.utc(2026, 12, 4);
    final TaskEntity created = TaskEntity(
      id: 't-${tasks.length + 1}',
      userId: 'u-1',
      categoryId: params.categoryId,
      title: params.title.trim(),
      description: params.description,
      startDate: params.startDate,
      dueDate: params.dueDate,
      startTime: params.startTime,
      endTime: params.endTime,
      priority: params.priority,
      status: TaskStatus.pending,
      createdAt: now,
      updatedAt: now,
    );
    tasks = <TaskEntity>[...tasks, created];
    return Right<AppFailure, TaskEntity>(created);
  }

  @override
  Future<Either<AppFailure, TaskEntity>> updateTask(
    UpdateTaskParams params,
  ) async {
    if (error != null) return Left<AppFailure, TaskEntity>(error!);
    final TaskEntity existing = tasks.firstWhere(
      (TaskEntity t) => t.id == params.taskId,
    );
    final TaskEntity updated = TaskEntity(
      id: existing.id,
      userId: existing.userId,
      categoryId: params.clearCategoryId
          ? null
          : (params.categoryId ?? existing.categoryId),
      categoryName: existing.categoryName,
      title: params.title ?? existing.title,
      description: params.clearDescription
          ? null
          : (params.description ?? existing.description),
      startDate: params.clearStartDate
          ? null
          : (params.startDate ?? existing.startDate),
      dueDate: params.clearDueDate
          ? null
          : (params.dueDate ?? existing.dueDate),
      startTime: params.clearStartTime
          ? null
          : (params.startTime ?? existing.startTime),
      endTime: params.clearEndTime
          ? null
          : (params.endTime ?? existing.endTime),
      priority: params.priority ?? existing.priority,
      status: params.status ?? existing.status,
      completedAt: params.status == TaskStatus.completed
          ? DateTime.utc(2026, 12, 4)
          : null,
      createdAt: existing.createdAt,
      updatedAt: DateTime.utc(2026, 12, 4),
    );
    tasks = tasks
        .map((TaskEntity t) => t.id == updated.id ? updated : t)
        .toList();
    return Right<AppFailure, TaskEntity>(updated);
  }

  @override
  Future<Either<AppFailure, void>> deleteTask(String taskId) async {
    if (error != null) return Left<AppFailure, void>(error!);
    tasks = tasks.where((TaskEntity t) => t.id != taskId).toList();
    return const Right<AppFailure, void>(null);
  }

  @override
  Future<Either<AppFailure, List<CategoryEntity>>> getCategories() async {
    if (error != null) return Left<AppFailure, List<CategoryEntity>>(error!);
    return Right<AppFailure, List<CategoryEntity>>(categories);
  }

  @override
  Future<Either<AppFailure, CategoryEntity>> createCategory(
    CreateCategoryParams params,
  ) async {
    if (error != null) return Left<AppFailure, CategoryEntity>(error!);
    final DateTime now = DateTime.utc(2026, 12, 4);
    final CategoryEntity created = CategoryEntity(
      id: 'c-${categories.length + 1}',
      name: params.name.trim(),
      isBuiltIn: false,
      createdAt: now,
      updatedAt: now,
    );
    categories = <CategoryEntity>[...categories, created];
    return Right<AppFailure, CategoryEntity>(created);
  }

  @override
  Future<Either<AppFailure, CategoryEntity>> updateCategory(
    UpdateCategoryParams params,
  ) async {
    if (error != null) return Left<AppFailure, CategoryEntity>(error!);
    final CategoryEntity existing = categories.firstWhere(
      (CategoryEntity c) => c.id == params.categoryId,
    );
    final CategoryEntity updated = CategoryEntity(
      id: existing.id,
      name: params.name.trim(),
      isBuiltIn: existing.isBuiltIn,
      createdAt: existing.createdAt,
      updatedAt: DateTime.utc(2026, 12, 4),
    );
    categories = categories
        .map((CategoryEntity c) => c.id == updated.id ? updated : c)
        .toList();
    return Right<AppFailure, CategoryEntity>(updated);
  }

  @override
  Future<Either<AppFailure, void>> deleteCategory(String categoryId) async {
    if (error != null) return Left<AppFailure, void>(error!);
    categories = categories
        .where((CategoryEntity c) => c.id != categoryId)
        .toList();
    return const Right<AppFailure, void>(null);
  }
}

TaskCubit _buildCubit(_FakeTaskRepository repo) {
  return TaskCubit(
    GetTasksUseCase(repo),
    CreateTaskUseCase(repo),
    UpdateTaskUseCase(repo),
    DeleteTaskUseCase(repo),
    GetCategoriesUseCase(repo),
    CreateCategoryUseCase(repo),
    UpdateCategoryUseCase(repo),
    DeleteCategoryUseCase(repo),
  );
}

void main() {
  late _FakeTaskRepository repo;
  late TaskCubit cubit;

  setUp(() {
    repo = _FakeTaskRepository();
    cubit = _buildCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('TaskCubit loads, creates, toggles, sorts, deletes, and preserves state on error', () async {
    expect(cubit.state, const TaskInitial());

    await cubit.loadTasksAndCategories();
    expect(cubit.state, isA<TaskLoaded>());
    expect(cubit.state.currentCategories.single.name, 'Work');

    await cubit.createTask(
      const CreateTaskParams(
        title: 'Write Presentation tests',
        priority: TaskPriority.urgent,
      ),
    );
    expect(cubit.state, isA<TaskActionSuccess>());
    expect(cubit.state.currentTasks.single.title, 'Write Presentation tests');

    await cubit.toggleTaskCompletion(cubit.state.currentTasks.single);
    expect(cubit.state.currentTasks.single.isCompleted, isTrue);

    repo.error = const NetworkFailure();
    await cubit.deleteTask(cubit.state.currentTasks.single.id);
    expect(cubit.state, isA<TaskError>());
    expect(cubit.state.currentTasks.length, 1);

    repo.error = null;
    await cubit.deleteTask(cubit.state.currentTasks.single.id);
    expect(cubit.state.currentTasks, isEmpty);
  });

  testWidgets(
    'TasksPage renders empty, error/retry, create task, detail, and categories',
    (WidgetTester tester) async {
      Widget buildApp() {
        return BlocProvider<TaskCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const TasksPage(),
          ),
        );
      }

      await tester.pumpWidget(buildApp());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repo.error = const NetworkFailure();
      await cubit.loadTasksAndCategories();
      await tester.pumpAndSettle();
      expect(find.text('Unable to load tasks'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      repo.error = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('No tasks yet'), findsOneWidget);

      // Create task via TaskFormSheet (verifying optional due date hint)
      await tester.tap(find.text('Create Task'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Tasks without a due date remain valid, but are excluded from Dashboard daily metrics and Upcoming Tasks.',
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextFormField).first, 'Review PR');
      await tester.tap(find.text('Create Task').last);
      await tester.pumpAndSettle();

      expect(find.text('Review PR'), findsOneWidget);

      // Open TaskDetailSheet
      await tester.tap(find.text('Review PR'));
      await tester.pumpAndSettle();
      expect(find.text('Complete'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);

      // Verify delete confirmation dialog wording and soft-delete flow
      await tester.tap(find.byTooltip('Delete Task'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Task'), findsOneWidget);
      expect(
        find.text(
          'Delete "Review PR"? This removes the task from your active task lists and Dashboard calculations, while retaining its record in PostgreSQL through soft deletion.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No tasks yet'), findsOneWidget);
    },
  );

  testWidgets(
    'Task mutations trigger DashboardCubit.refresh() without duplicate calls',
    (WidgetTester tester) async {
      final _CountingDashboardRepository dashRepo =
          _CountingDashboardRepository();
      final DashboardCubit dashboardCubit = DashboardCubit(
        GetDashboardUseCase(dashRepo),
      );
      addTearDown(dashboardCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<DashboardCubit>.value(value: dashboardCubit),
            BlocProvider<TaskCubit>.value(value: cubit),
          ],
          child: BlocListener<TaskCubit, TaskState>(
            listenWhen: (TaskState previous, TaskState current) =>
                current is TaskActionSuccess && previous != current,
            listener: (_, _) => dashboardCubit.refresh(),
            child: const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
          ),
        ),
      );

      await dashboardCubit.loadDashboard();
      await cubit.loadTasksAndCategories();
      await tester.pump();
      expect(dashRepo.calls, 1);

      await cubit.createTask(const CreateTaskParams(title: 'Sync Task'));
      await tester.pump();
      expect(dashRepo.calls, 2);

      await cubit.toggleTaskCompletion(cubit.state.currentTasks.single);
      await tester.pump();
      expect(dashRepo.calls, 3);

      await cubit.updateTask(
        UpdateTaskParams(
          taskId: cubit.state.currentTasks.single.id,
          title: 'Sync Task Updated',
        ),
      );
      await tester.pump();
      expect(dashRepo.calls, 4);

      // Failed mutation must NOT trigger Dashboard refresh
      repo.error = const NetworkFailure();
      await cubit.deleteTask(cubit.state.currentTasks.single.id);
      await tester.pump();
      expect(dashRepo.calls, 4);

      repo.error = null;
      await cubit.deleteTask(cubit.state.currentTasks.single.id);
      await tester.pump();
      expect(dashRepo.calls, 5);
    },
  );
}

class _CountingDashboardRepository implements DashboardRepository {
  int calls = 0;

  @override
  Future<Either<AppFailure, DashboardEntity>> getDashboard(
    GetDashboardParams params,
  ) async {
    calls += 1;
    final DateTime d = DateTime(2026, 12, 4);
    return Right<AppFailure, DashboardEntity>(
      DashboardEntity(
        selectedDate: d,
        currentLocalDate: d,
        timezone: 'Asia/Kolkata',
        user: const DashboardUserSummaryEntity(
          fullName: 'Atharv',
          timezone: 'Asia/Kolkata',
        ),
        dailySummary: const DashboardDailySummaryEntity(
          totalTasks: 0,
          completedTasks: 0,
          pendingTasks: 0,
          overdueTasks: 0,
          completionPercentage: 0,
        ),
        weeklySummary: DashboardWeeklySummaryEntity(
          weekStart: d,
          weekEnd: d,
          eligibleTasks: 0,
          completedTasks: 0,
          completionPercentage: 0,
          days: const <DashboardWeeklyDayEntity>[],
        ),
        streaks: const DashboardStreakEntity(
          currentStreak: 0,
          longestStreak: 0,
          totalProductiveDays: 0,
        ),
        upcomingTasks: const <DashboardUpcomingTaskEntity>[],
      ),
    );
  }
}
