import 'package:dartz/dartz.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';

class GetCategoriesUseCase {
  final TaskRepository _repository;

  const GetCategoriesUseCase(this._repository);

  Future<Either<AppFailure, List<CategoryEntity>>> execute() {
    return _repository.getCategories();
  }
}
