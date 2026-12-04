import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class DeleteCategoryUseCase {
  final TaskRepository _repository;

  const DeleteCategoryUseCase(this._repository);

  Future<Either<AppFailure, void>> execute(String categoryId) {
    if (categoryId.trim().isEmpty) {
      return Future<Either<AppFailure, void>>.value(
        const Left<AppFailure, void>(
          ValidationFailure('Category ID is required.'),
        ),
      );
    }
    return _repository.deleteCategory(categoryId);
  }
}
