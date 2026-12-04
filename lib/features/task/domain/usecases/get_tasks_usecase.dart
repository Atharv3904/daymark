import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository _repository;

  const GetTasksUseCase(this._repository);

  Future<Either<AppFailure, List<TaskEntity>>> execute([
    GetTasksParams params = const GetTasksParams(),
  ]) {
    return _repository.getTasks(params);
  }
}
