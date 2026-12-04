import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/data/datasource/task_remote_datasource.dart';
import 'package:daymark_tracking/features/task/data/model/category_model.dart';
import 'package:daymark_tracking/features/task/data/model/task_model.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _dataSource;

  TaskRepositoryImpl(this._dataSource);

  @override
  Future<Either<AppFailure, List<TaskEntity>>> getTasks(
    GetTasksParams params,
  ) async {
    try {
      final List<TaskModel> models = await _dataSource.getTasks(params);
      return Right<AppFailure, List<TaskEntity>>(
        models.map((TaskModel m) => m.toEntity()).toList(),
      );
    } on AppException catch (e) {
      return Left<AppFailure, List<TaskEntity>>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, List<TaskEntity>>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, TaskEntity>> getTaskById(String taskId) async {
    try {
      final TaskModel model = await _dataSource.getTaskById(taskId);
      return Right<AppFailure, TaskEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, TaskEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, TaskEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, TaskEntity>> createTask(
    CreateTaskParams params,
  ) async {
    try {
      final TaskModel model = await _dataSource.createTask(params);
      return Right<AppFailure, TaskEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, TaskEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, TaskEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, TaskEntity>> updateTask(
    UpdateTaskParams params,
  ) async {
    try {
      final TaskModel model = await _dataSource.updateTask(params);
      return Right<AppFailure, TaskEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, TaskEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, TaskEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> deleteTask(String taskId) async {
    try {
      await _dataSource.deleteTask(taskId);
      return const Right<AppFailure, void>(null);
    } on AppException catch (e) {
      return Left<AppFailure, void>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, void>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, List<CategoryEntity>>> getCategories() async {
    try {
      final List<CategoryModel> models = await _dataSource.getCategories();
      return Right<AppFailure, List<CategoryEntity>>(
        models.map((CategoryModel m) => m.toEntity()).toList(),
      );
    } on AppException catch (e) {
      return Left<AppFailure, List<CategoryEntity>>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, List<CategoryEntity>>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, CategoryEntity>> createCategory(
    CreateCategoryParams params,
  ) async {
    try {
      final CategoryModel model = await _dataSource.createCategory(params);
      return Right<AppFailure, CategoryEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CategoryEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, CategoryEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, CategoryEntity>> updateCategory(
    UpdateCategoryParams params,
  ) async {
    try {
      final CategoryModel model = await _dataSource.updateCategory(params);
      return Right<AppFailure, CategoryEntity>(model.toEntity());
    } on AppException catch (e) {
      return Left<AppFailure, CategoryEntity>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, CategoryEntity>(ServerFailure());
    }
  }

  @override
  Future<Either<AppFailure, void>> deleteCategory(String categoryId) async {
    try {
      await _dataSource.deleteCategory(categoryId);
      return const Right<AppFailure, void>(null);
    } on AppException catch (e) {
      return Left<AppFailure, void>(_mapExceptionToFailure(e));
    } catch (_) {
      return const Left<AppFailure, void>(ServerFailure());
    }
  }

  AppFailure _mapExceptionToFailure(AppException e) {
    if (e is NetworkException) {
      return const NetworkFailure();
    }
    if (e is UnauthorizedException) {
      return const SessionExpiredFailure();
    }
    if (e is ValidationException || e is ConflictException) {
      return ValidationFailure(e.message);
    }
    if (e is RateLimitException) {
      return const RateLimitFailure();
    }
    return ServerFailure(e.message);
  }
}
