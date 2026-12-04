import 'package:daymark_tracking/features/task/data/model/category_model.dart';
import 'package:daymark_tracking/features/task/data/model/task_model.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks(GetTasksParams params);
  Future<TaskModel> getTaskById(String taskId);
  Future<TaskModel> createTask(CreateTaskParams params);
  Future<TaskModel> updateTask(UpdateTaskParams params);
  Future<void> deleteTask(String taskId);

  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel> createCategory(CreateCategoryParams params);
  Future<CategoryModel> updateCategory(UpdateCategoryParams params);
  Future<void> deleteCategory(String categoryId);
}
