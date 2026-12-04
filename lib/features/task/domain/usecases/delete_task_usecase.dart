import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class DeleteTaskUseCase {
  final TaskRepository _repository;

  const DeleteTaskUseCase(this._repository);

  Future<Either<AppFailure, void>> execute(String taskId) {
    if (taskId.trim().isEmpty) {
      return Future<Either<AppFailure, void>>.value(
        const Left<AppFailure, void>(ValidationFailure('Task ID is required.')),
      );
    }
    return _repository.deleteTask(taskId);
  }
}
