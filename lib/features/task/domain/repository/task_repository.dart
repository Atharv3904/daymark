import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';

abstract class TaskRepository {
  Future<Either<AppFailure, List<TaskEntity>>> getTasks(GetTasksParams params);
  Future<Either<AppFailure, TaskEntity>> getTaskById(String taskId);
  Future<Either<AppFailure, TaskEntity>> createTask(CreateTaskParams params);
  Future<Either<AppFailure, TaskEntity>> updateTask(UpdateTaskParams params);
  Future<Either<AppFailure, void>> deleteTask(String taskId);

  Future<Either<AppFailure, List<CategoryEntity>>> getCategories();
  Future<Either<AppFailure, CategoryEntity>> createCategory(
    CreateCategoryParams params,
  );
  Future<Either<AppFailure, CategoryEntity>> updateCategory(
    UpdateCategoryParams params,
  );
  Future<Either<AppFailure, void>> deleteCategory(String categoryId);
}
