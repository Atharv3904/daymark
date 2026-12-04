import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class UpdateTaskUseCase {
  final TaskRepository _repository;

  const UpdateTaskUseCase(this._repository);

  Future<Either<AppFailure, TaskEntity>> execute(UpdateTaskParams params) {
    final String? validationError = params.validate();
    if (validationError != null) {
      return Future<Either<AppFailure, TaskEntity>>.value(
        Left<AppFailure, TaskEntity>(ValidationFailure(validationError)),
      );
    }
    return _repository.updateTask(params);
  }
}
