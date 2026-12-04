import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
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
import 'package:daymark_tracking/features/task/domain/usecases/get_task_by_id_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_tasks_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_task_usecase.dart';

class _FakeTaskRepository implements TaskRepository {
  int calls = 0;

  static final DateTime _now = DateTime.utc(2026, 12, 4, 10, 0);

  static TaskEntity sampleTask({
    String id = 'task-1',
    String title = 'Ship Task Domain',
    TaskPriority priority = TaskPriority.high,
    TaskStatus status = TaskStatus.pending,
  }) {
    return TaskEntity(
      id: id,
      userId: 'user-1',
      title: title,
      priority: priority,
      status: status,
      createdAt: _now,
      updatedAt: _now,
    );
  }

  static CategoryEntity sampleCategory({
    String id = 'cat-1',
    String name = 'Deep Work',
    bool isBuiltIn = false,
  }) {
    return CategoryEntity(
      id: id,
      name: name,
      isBuiltIn: isBuiltIn,
      createdAt: _now,
      updatedAt: _now,
    );
  }

  @override
  Future<Either<AppFailure, List<TaskEntity>>> getTasks(
    GetTasksParams params,
  ) async {
    calls += 1;
    return Right<AppFailure, List<TaskEntity>>(<TaskEntity>[sampleTask()]);
  }

  @override
  Future<Either<AppFailure, TaskEntity>> getTaskById(String taskId) async {
    calls += 1;
    return Right<AppFailure, TaskEntity>(sampleTask(id: taskId));
  }

  @override
  Future<Either<AppFailure, TaskEntity>> createTask(
    CreateTaskParams params,
  ) async {
    calls += 1;
    return Right<AppFailure, TaskEntity>(
      sampleTask(title: params.title, priority: params.priority),
    );
  }

  @override
  Future<Either<AppFailure, TaskEntity>> updateTask(
    UpdateTaskParams params,
  ) async {
    calls += 1;
    return Right<AppFailure, TaskEntity>(
      sampleTask(
        id: params.taskId,
        title: params.title ?? 'Ship Task Domain',
        status: params.status ?? TaskStatus.pending,
      ),
    );
  }

  @override
  Future<Either<AppFailure, void>> deleteTask(String taskId) async {
    calls += 1;
    return const Right<AppFailure, void>(null);
  }

  @override
  Future<Either<AppFailure, List<CategoryEntity>>> getCategories() async {
    calls += 1;
    return Right<AppFailure, List<CategoryEntity>>(<CategoryEntity>[
      sampleCategory(isBuiltIn: true, name: 'Work'),
    ]);
  }

  @override
  Future<Either<AppFailure, CategoryEntity>> createCategory(
    CreateCategoryParams params,
  ) async {
    calls += 1;
    return Right<AppFailure, CategoryEntity>(sampleCategory(name: params.name));
  }

  @override
  Future<Either<AppFailure, CategoryEntity>> updateCategory(
    UpdateCategoryParams params,
  ) async {
    calls += 1;
    return Right<AppFailure, CategoryEntity>(
      sampleCategory(id: params.categoryId, name: params.name),
    );
  }

  @override
  Future<Either<AppFailure, void>> deleteCategory(String categoryId) async {
    calls += 1;
    return const Right<AppFailure, void>(null);
  }
}

void main() {
  late _FakeTaskRepository repository;

  setUp(() {
    repository = _FakeTaskRepository();
  });

  test('TaskPriority ranks urgent > high > medium > low', () {
    expect(TaskPriority.urgent.rank, greaterThan(TaskPriority.high.rank));
    expect(TaskPriority.high.rank, greaterThan(TaskPriority.medium.rank));
    expect(TaskPriority.medium.rank, greaterThan(TaskPriority.low.rank));
    expect(TaskPriority.fromApiValue('urgent'), TaskPriority.urgent);
    expect(TaskPriority.fromApiValue('unknown'), TaskPriority.medium);
  });

  test('TaskStatus enforces approved transition matrix', () {
    expect(TaskStatus.pending.canTransitionTo(TaskStatus.inProgress), isTrue);
    expect(TaskStatus.pending.canTransitionTo(TaskStatus.completed), isTrue);
    expect(TaskStatus.pending.canTransitionTo(TaskStatus.cancelled), isTrue);
    expect(TaskStatus.inProgress.canTransitionTo(TaskStatus.pending), isTrue);
    expect(TaskStatus.completed.canTransitionTo(TaskStatus.pending), isTrue);
    expect(TaskStatus.completed.canTransitionTo(TaskStatus.cancelled), isFalse);
    expect(TaskStatus.cancelled.canTransitionTo(TaskStatus.pending), isFalse);
    expect(TaskStatus.cancelled.canTransitionTo(TaskStatus.completed), isFalse);
  });

  test(
    'CreateTaskUseCase validates title and date/time bounds before repository',
    () async {
      final CreateTaskUseCase useCase = CreateTaskUseCase(repository);

      final emptyTitle = await useCase.execute(
        const CreateTaskParams(title: '   '),
      );
      expect(emptyTitle.isLeft(), isTrue);
      expect(repository.calls, 0);

      final badDates = await useCase.execute(
        CreateTaskParams(
          title: 'Task',
          startDate: DateTime(2026, 12, 5),
          dueDate: DateTime(2026, 12, 4),
        ),
      );
      expect(
        badDates,
        const Left<AppFailure, TaskEntity>(
          ValidationFailure('Due date must be on or after start date.'),
        ),
      );
      expect(repository.calls, 0);

      final badTimes = await useCase.execute(
        CreateTaskParams(
          title: 'Task',
          startDate: DateTime(2026, 12, 4),
          dueDate: DateTime(2026, 12, 4),
          startTime: '14:00:00',
          endTime: '13:00:00',
        ),
      );
      expect(
        badTimes,
        const Left<AppFailure, TaskEntity>(
          ValidationFailure('End time must be after start time.'),
        ),
      );
      expect(repository.calls, 0);

      final valid = await useCase.execute(
        const CreateTaskParams(
          title: 'Valid Task',
          priority: TaskPriority.urgent,
        ),
      );
      expect(valid.isRight(), isTrue);
      expect(repository.calls, 1);
    },
  );

  test(
    'Task and Category CRUD use cases delegate and validate IDs/names',
    () async {
      final getTasks = GetTasksUseCase(repository);
      final getTaskById = GetTaskByIdUseCase(repository);
      final updateTask = UpdateTaskUseCase(repository);
      final deleteTask = DeleteTaskUseCase(repository);
      final getCategories = GetCategoriesUseCase(repository);
      final createCategory = CreateCategoryUseCase(repository);
      final updateCategory = UpdateCategoryUseCase(repository);
      final deleteCategory = DeleteCategoryUseCase(repository);

      expect((await getTasks.execute()).isRight(), isTrue);
      expect((await getTaskById.execute('')).isLeft(), isTrue);
      expect((await getTaskById.execute('task-1')).isRight(), isTrue);
      expect(
        (await updateTask.execute(
          const UpdateTaskParams(
            taskId: 'task-1',
            status: TaskStatus.completed,
          ),
        )).isRight(),
        isTrue,
      );
      expect((await deleteTask.execute('')).isLeft(), isTrue);
      expect((await deleteTask.execute('task-1')).isRight(), isTrue);

      expect((await getCategories.execute()).isRight(), isTrue);
      expect(
        (await createCategory.execute(const CreateCategoryParams(name: '  ')))
            .isLeft(),
        isTrue,
      );
      expect(
        (await createCategory.execute(
          const CreateCategoryParams(name: 'Focus'),
        )).isRight(),
        isTrue,
      );
      expect(
        (await updateCategory.execute(
          const UpdateCategoryParams(categoryId: 'cat-1', name: 'Renamed'),
        )).isRight(),
        isTrue,
      );
      expect((await deleteCategory.execute('')).isLeft(), isTrue);
      expect((await deleteCategory.execute('cat-1')).isRight(), isTrue);
    },
  );
}
