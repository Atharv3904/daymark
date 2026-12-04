import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class GetTaskByIdUseCase {
  final TaskRepository _repository;

  const GetTaskByIdUseCase(this._repository);

  Future<Either<AppFailure, TaskEntity>> execute(String taskId) {
    if (taskId.trim().isEmpty) {
      return Future<Either<AppFailure, TaskEntity>>.value(
        const Left<AppFailure, TaskEntity>(
          ValidationFailure('Task ID is required.'),
        ),
      );
    }
    return _repository.getTaskById(taskId);
  }
}
