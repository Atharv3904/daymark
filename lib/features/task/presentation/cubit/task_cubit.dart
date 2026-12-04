import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_categories_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_tasks_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_task_usecase.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final CreateCategoryUseCase _createCategoryUseCase;
  final UpdateCategoryUseCase _updateCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;

  TaskCubit(
    this._getTasksUseCase,
    this._createTaskUseCase,
    this._updateTaskUseCase,
    this._deleteTaskUseCase,
    this._getCategoriesUseCase,
    this._createCategoryUseCase,
    this._updateCategoryUseCase,
    this._deleteCategoryUseCase,
  ) : super(const TaskInitial());

  Future<void> loadTasksAndCategories({
    GetTasksParams? filter,
    TaskSortOption? sort,
  }) async {
    if (state is TaskLoading || state is TaskSubmitting) {
      return;
    }
    final GetTasksParams activeFilter = filter ?? state.currentFilter;
    final TaskSortOption activeSort = sort ?? state.currentSort;

    emit(
      TaskLoading(
        tasks: state.currentTasks,
        categories: state.currentCategories,
        filter: activeFilter,
        sort: activeSort,
      ),
    );

    final tasksResult = await _getTasksUseCase.execute(activeFilter);
    final categoriesResult = await _getCategoriesUseCase.execute();

    List<TaskEntity> loadedTasks = state.currentTasks;
    List<CategoryEntity> loadedCategories = state.currentCategories;

    final AppFailure? tasksFailure = tasksResult.fold((AppFailure f) => f, (
      List<TaskEntity> t,
    ) {
      loadedTasks = _sortTasks(t, activeSort);
      return null;
    });

    if (tasksFailure != null) {
      emit(
        TaskError(
          failure: tasksFailure,
          tasks: loadedTasks,
          categories: loadedCategories,
          filter: activeFilter,
          sort: activeSort,
        ),
      );
      return;
    }

    final AppFailure? categoriesFailure = categoriesResult.fold(
      (AppFailure f) => f,
      (List<CategoryEntity> c) {
        loadedCategories = List<CategoryEntity>.unmodifiable(c);
        return null;
      },
    );

    if (categoriesFailure != null) {
      emit(
        TaskError(
          failure: categoriesFailure,
          tasks: loadedTasks,
          categories: loadedCategories,
          filter: activeFilter,
          sort: activeSort,
        ),
      );
      return;
    }

    emit(
      TaskLoaded(
        tasks: loadedTasks,
        categories: loadedCategories,
        filter: activeFilter,
        sort: activeSort,
      ),
    );
  }

  Future<void> applyFilter(GetTasksParams filter) {
    return loadTasksAndCategories(filter: filter);
  }

  void setSort(TaskSortOption sort) {
    final List<TaskEntity> sorted = _sortTasks(state.currentTasks, sort);
    emit(
      TaskLoaded(
        tasks: sorted,
        categories: state.currentCategories,
        filter: state.currentFilter,
        sort: sort,
      ),
    );
  }

  Future<void> createTask(CreateTaskParams params) async {
    if (state is TaskSubmitting) return;
    final List<TaskEntity> prevTasks = state.currentTasks;
    final List<CategoryEntity> prevCategories = state.currentCategories;
    final GetTasksParams filter = state.currentFilter;
    final TaskSortOption sort = state.currentSort;

    emit(
      TaskSubmitting(
        tasks: prevTasks,
        categories: prevCategories,
        filter: filter,
        sort: sort,
      ),
    );

    final result = await _createTaskUseCase.execute(params);
    result.fold(
      (AppFailure failure) => emit(
        TaskError(
          failure: failure,
          tasks: prevTasks,
          categories: prevCategories,
          filter: filter,
          sort: sort,
        ),
      ),
      (TaskEntity created) {
        final List<TaskEntity> updated = _sortTasks(<TaskEntity>[
          ...prevTasks,
          created,
        ], sort);
        emit(
          TaskActionSuccess(
            tasks: updated,
            categories: prevCategories,
            message: 'Task created.',
            filter: filter,
            sort: sort,
          ),
        );
      },
    );
  }

  Future<void> updateTask(
    UpdateTaskParams params, {
    String successMessage = 'Task updated.',
  }) async {
    if (state is TaskSubmitting) return;
    final List<TaskEntity> prevTasks = state.currentTasks;
    final List<CategoryEntity> prevCategories = state.currentCategories;
    final GetTasksParams filter = state.currentFilter;
    final TaskSortOption sort = state.currentSort;

    emit(
      TaskSubmitting(
        tasks: prevTasks,
        categories: prevCategories,
        filter: filter,
        sort: sort,
      ),
    );

    final result = await _updateTaskUseCase.execute(params);
    result.fold(
      (AppFailure failure) => emit(
        TaskError(
          failure: failure,
          tasks: prevTasks,
          categories: prevCategories,
          filter: filter,
          sort: sort,
        ),
      ),
      (TaskEntity updatedTask) {
        final List<TaskEntity> updatedList = _sortTasks(
          prevTasks
              .map((TaskEntity t) => t.id == updatedTask.id ? updatedTask : t)
              .toList(),
          sort,
        );
        emit(
          TaskActionSuccess(
            tasks: updatedList,
            categories: prevCategories,
            message: successMessage,
            filter: filter,
            sort: sort,
          ),
        );
      },
    );
  }

  Future<void> toggleTaskCompletion(TaskEntity task) {
    final TaskStatus nextStatus = task.isCompleted
        ? TaskStatus.pending
        : TaskStatus.completed;
    return updateTask(
      UpdateTaskParams(taskId: task.id, status: nextStatus),
      successMessage: nextStatus == TaskStatus.completed
          ? 'Task completed.'
          : 'Task reopened.',
    );
  }

  Future<void> deleteTask(String taskId) async {
    if (state is TaskSubmitting) return;
    final List<TaskEntity> prevTasks = state.currentTasks;
    final List<CategoryEntity> prevCategories = state.currentCategories;
    final GetTasksParams filter = state.currentFilter;
    final TaskSortOption sort = state.currentSort;

    emit(
      TaskSubmitting(
        tasks: prevTasks,
        categories: prevCategories,
        filter: filter,
        sort: sort,
      ),
    );

    final result = await _deleteTaskUseCase.execute(taskId);
    result.fold(
      (AppFailure failure) => emit(
        TaskError(
          failure: failure,
          tasks: prevTasks,
          categories: prevCategories,
          filter: filter,
          sort: sort,
        ),
      ),
      (_) {
        final List<TaskEntity> remaining = List<TaskEntity>.unmodifiable(
          prevTasks.where((TaskEntity t) => t.id != taskId),
        );
        emit(
          TaskActionSuccess(
            tasks: remaining,
            categories: prevCategories,
            message: 'Task deleted.',
            filter: filter,
            sort: sort,
          ),
        );
      },
    );
  }

  Future<void> createCategory(CreateCategoryParams params) async {
    if (state is TaskSubmitting) return;
    final List<TaskEntity> prevTasks = state.currentTasks;
    final List<CategoryEntity> prevCategories = state.currentCategories;
    final GetTasksParams filter = state.currentFilter;
    final TaskSortOption sort = state.currentSort;

    emit(
      TaskSubmitting(
        tasks: prevTasks,
        categories: prevCategories,
        filter: filter,
        sort: sort,
      ),
    );

    final result = await _createCategoryUseCase.execute(params);
    result.fold(
      (AppFailure failure) => emit(
        TaskError(
          failure: failure,
          tasks: prevTasks,
          categories: prevCategories,
          filter: filter,
          sort: sort,
        ),
      ),
      (CategoryEntity created) {
        final List<CategoryEntity> updated = List<CategoryEntity>.unmodifiable(
          <CategoryEntity>[...prevCategories, created],
        );
        emit(
          TaskActionSuccess(
            tasks: prevTasks,
            categories: updated,
            message: 'Category created.',
            filter: filter,
            sort: sort,
          ),
        );
      },
    );
  }

  Future<void> updateCategory(UpdateCategoryParams params) async {
    if (state is TaskSubmitting) return;
    final List<TaskEntity> prevTasks = state.currentTasks;
    final List<CategoryEntity> prevCategories = state.currentCategories;
    final GetTasksParams filter = state.currentFilter;
    final TaskSortOption sort = state.currentSort;

    emit(
      TaskSubmitting(
        tasks: prevTasks,
        categories: prevCategories,
        filter: filter,
        sort: sort,
      ),
    );

    final result = await _updateCategoryUseCase.execute(params);
    result.fold(
      (AppFailure failure) => emit(
        TaskError(
          failure: failure,
          tasks: prevTasks,
          categories: prevCategories,
          filter: filter,
          sort: sort,
        ),
      ),
      (CategoryEntity updatedCategory) {
        final List<CategoryEntity> updated = List<CategoryEntity>.unmodifiable(
          prevCategories.map(
            (CategoryEntity c) =>
                c.id == updatedCategory.id ? updatedCategory : c,
          ),
        );
        emit(
          TaskActionSuccess(
            tasks: prevTasks,
            categories: updated,
            message: 'Category updated.',
            filter: filter,
            sort: sort,
          ),
        );
      },
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    if (state is TaskSubmitting) return;
    final List<TaskEntity> prevTasks = state.currentTasks;
    final List<CategoryEntity> prevCategories = state.currentCategories;
    final GetTasksParams filter = state.currentFilter;
    final TaskSortOption sort = state.currentSort;

    emit(
      TaskSubmitting(
        tasks: prevTasks,
        categories: prevCategories,
        filter: filter,
        sort: sort,
      ),
    );

    final result = await _deleteCategoryUseCase.execute(categoryId);
    result.fold(
      (AppFailure failure) => emit(
        TaskError(
          failure: failure,
          tasks: prevTasks,
          categories: prevCategories,
          filter: filter,
          sort: sort,
        ),
      ),
      (_) {
        final List<CategoryEntity> remainingCategories =
            List<CategoryEntity>.unmodifiable(
              prevCategories.where((CategoryEntity c) => c.id != categoryId),
            );
        final List<TaskEntity> updatedTasks = List<TaskEntity>.unmodifiable(
          prevTasks.map(
            (TaskEntity t) => t.categoryId == categoryId
                ? TaskEntity(
                    id: t.id,
                    userId: t.userId,
                    categoryId: null,
                    categoryName: null,
                    title: t.title,
                    description: t.description,
                    startDate: t.startDate,
                    dueDate: t.dueDate,
                    startTime: t.startTime,
                    endTime: t.endTime,
                    priority: t.priority,
                    status: t.status,
                    completedAt: t.completedAt,
                    createdAt: t.createdAt,
                    updatedAt: t.updatedAt,
                  )
                : t,
          ),
        );
        emit(
          TaskActionSuccess(
            tasks: updatedTasks,
            categories: remainingCategories,
            message: 'Category deleted.',
            filter: filter,
            sort: sort,
          ),
        );
      },
    );
  }

  List<TaskEntity> _sortTasks(List<TaskEntity> source, TaskSortOption sort) {
    final List<TaskEntity> copy = List<TaskEntity>.from(source);
    switch (sort) {
      case TaskSortOption.dueDateAsc:
        copy.sort((TaskEntity a, TaskEntity b) {
          if (a.dueDate == null && b.dueDate != null) return 1;
          if (a.dueDate != null && b.dueDate == null) return -1;
          if (a.dueDate != null && b.dueDate != null) {
            final int dateCmp = a.dueDate!.compareTo(b.dueDate!);
            if (dateCmp != 0) return dateCmp;
          }
          final int prioCmp = b.priority.rank.compareTo(a.priority.rank);
          if (prioCmp != 0) return prioCmp;
          return a.createdAt.compareTo(b.createdAt);
        });
      case TaskSortOption.priorityDesc:
        copy.sort((TaskEntity a, TaskEntity b) {
          final int prioCmp = b.priority.rank.compareTo(a.priority.rank);
          if (prioCmp != 0) return prioCmp;
          if (a.dueDate == null && b.dueDate != null) return 1;
          if (a.dueDate != null && b.dueDate == null) return -1;
          if (a.dueDate != null && b.dueDate != null) {
            return a.dueDate!.compareTo(b.dueDate!);
          }
          return a.createdAt.compareTo(b.createdAt);
        });
      case TaskSortOption.createdAtDesc:
        copy.sort(
          (TaskEntity a, TaskEntity b) => b.createdAt.compareTo(a.createdAt),
        );
    }
    return List<TaskEntity>.unmodifiable(copy);
  }

  void reset() => emit(const TaskInitial());
}
