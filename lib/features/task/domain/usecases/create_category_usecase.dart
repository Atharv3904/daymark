import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class CreateCategoryUseCase {
  final TaskRepository _repository;

  const CreateCategoryUseCase(this._repository);

  Future<Either<AppFailure, CategoryEntity>> execute(
    CreateCategoryParams params,
  ) {
    final String? validationError = params.validate();
    if (validationError != null) {
      return Future<Either<AppFailure, CategoryEntity>>.value(
        Left<AppFailure, CategoryEntity>(ValidationFailure(validationError)),
      );
    }
    return _repository.createCategory(params);
  }
}
