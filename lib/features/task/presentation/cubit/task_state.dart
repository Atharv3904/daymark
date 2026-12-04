import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';

enum TaskSortOption {
  dueDateAsc('Due Date'),
  priorityDesc('Priority'),
  createdAtDesc('Newest');

  final String label;

  const TaskSortOption(this.label);
}

sealed class TaskState extends Equatable {
  const TaskState();

  List<TaskEntity> get currentTasks => switch (this) {
    TaskInitial() => const <TaskEntity>[],
    TaskLoading(:final List<TaskEntity> tasks) => tasks,
    TaskLoaded(:final List<TaskEntity> tasks) => tasks,
    TaskSubmitting(:final List<TaskEntity> tasks) => tasks,
    TaskActionSuccess(:final List<TaskEntity> tasks) => tasks,
    TaskError(:final List<TaskEntity> tasks) => tasks,
  };

  List<CategoryEntity> get currentCategories => switch (this) {
    TaskInitial() => const <CategoryEntity>[],
    TaskLoading(:final List<CategoryEntity> categories) => categories,
    TaskLoaded(:final List<CategoryEntity> categories) => categories,
    TaskSubmitting(:final List<CategoryEntity> categories) => categories,
    TaskActionSuccess(:final List<CategoryEntity> categories) => categories,
    TaskError(:final List<CategoryEntity> categories) => categories,
  };

  GetTasksParams get currentFilter => switch (this) {
    TaskInitial() => const GetTasksParams(),
    TaskLoading(:final GetTasksParams filter) => filter,
    TaskLoaded(:final GetTasksParams filter) => filter,
    TaskSubmitting(:final GetTasksParams filter) => filter,
    TaskActionSuccess(:final GetTasksParams filter) => filter,
    TaskError(:final GetTasksParams filter) => filter,
  };

  TaskSortOption get currentSort => switch (this) {
    TaskInitial() => TaskSortOption.dueDateAsc,
    TaskLoading(:final TaskSortOption sort) => sort,
    TaskLoaded(:final TaskSortOption sort) => sort,
    TaskSubmitting(:final TaskSortOption sort) => sort,
    TaskActionSuccess(:final TaskSortOption sort) => sort,
    TaskError(:final TaskSortOption sort) => sort,
  };

  @override
  List<Object?> get props => <Object?>[];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  final List<TaskEntity> tasks;
  final List<CategoryEntity> categories;
  final GetTasksParams filter;
  final TaskSortOption sort;

  const TaskLoading({
    this.tasks = const <TaskEntity>[],
    this.categories = const <CategoryEntity>[],
    this.filter = const GetTasksParams(),
    this.sort = TaskSortOption.dueDateAsc,
  });

  @override
  List<Object?> get props => <Object?>[tasks, categories, filter, sort];
}

class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  final List<CategoryEntity> categories;
  final GetTasksParams filter;
  final TaskSortOption sort;

  const TaskLoaded({
    required this.tasks,
    required this.categories,
    this.filter = const GetTasksParams(),
    this.sort = TaskSortOption.dueDateAsc,
  });

  @override
  List<Object?> get props => <Object?>[tasks, categories, filter, sort];
}

class TaskSubmitting extends TaskState {
  final List<TaskEntity> tasks;
  final List<CategoryEntity> categories;
  final GetTasksParams filter;
  final TaskSortOption sort;

  const TaskSubmitting({
    required this.tasks,
    required this.categories,
    this.filter = const GetTasksParams(),
    this.sort = TaskSortOption.dueDateAsc,
  });

  @override
  List<Object?> get props => <Object?>[tasks, categories, filter, sort];
}

class TaskActionSuccess extends TaskState {
  final List<TaskEntity> tasks;
  final List<CategoryEntity> categories;
  final String message;
  final GetTasksParams filter;
  final TaskSortOption sort;

  const TaskActionSuccess({
    required this.tasks,
    required this.categories,
    required this.message,
    this.filter = const GetTasksParams(),
    this.sort = TaskSortOption.dueDateAsc,
  });

  @override
  List<Object?> get props => <Object?>[
    tasks,
    categories,
    message,
    filter,
    sort,
  ];
}

class TaskError extends TaskState {
  final AppFailure failure;
  final List<TaskEntity> tasks;
  final List<CategoryEntity> categories;
  final GetTasksParams filter;
  final TaskSortOption sort;

  const TaskError({
    required this.failure,
    this.tasks = const <TaskEntity>[],
    this.categories = const <CategoryEntity>[],
    this.filter = const GetTasksParams(),
    this.sort = TaskSortOption.dueDateAsc,
  });

  @override
  List<Object?> get props => <Object?>[
    failure,
    tasks,
    categories,
    filter,
    sort,
  ];
}
