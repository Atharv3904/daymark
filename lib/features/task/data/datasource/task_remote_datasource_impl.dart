import 'package:dio/dio.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/features/task/data/datasource/task_remote_datasource.dart';
import 'package:daymark_tracking/features/task/data/model/category_model.dart';
import 'package:daymark_tracking/features/task/data/model/task_model.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final DioClient _client;

  TaskRemoteDataSourceImpl(this._client);

  static const String _tasksPath = '/api/v1/tasks';
  static const String _categoriesPath = '/api/v1/categories';

  @override
  Future<List<TaskModel>> getTasks(GetTasksParams params) async {
    try {
      final Map<String, dynamic> query = TaskModel.getTasksQuery(params);
      final Response<dynamic> response = await _client.dio.get(
        _tasksPath,
        queryParameters: query.isEmpty ? null : query,
      );
      final dynamic data = response.data;
      if (data is! List<dynamic>) {
        throw const ServerException('Unexpected tasks list response format.');
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map(TaskModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> getTaskById(String taskId) async {
    try {
      final Response<dynamic> response = await _client.dio.get(
        '$_tasksPath/$taskId',
      );
      return _parseTask(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> createTask(CreateTaskParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.post(
        _tasksPath,
        data: TaskModel.createTaskPayload(params),
      );
      return _parseTask(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> updateTask(UpdateTaskParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.patch(
        '$_tasksPath/${params.taskId}',
        data: TaskModel.updateTaskPayload(params),
      );
      return _parseTask(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _client.dio.delete('$_tasksPath/$taskId');
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final Response<dynamic> response = await _client.dio.get(_categoriesPath);
      final dynamic data = response.data;
      if (data is! List<dynamic>) {
        throw const ServerException(
          'Unexpected categories list response format.',
        );
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<CategoryModel> createCategory(CreateCategoryParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.post(
        _categoriesPath,
        data: <String, dynamic>{'name': params.name.trim()},
      );
      return _parseCategory(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<CategoryModel> updateCategory(UpdateCategoryParams params) async {
    try {
      final Response<dynamic> response = await _client.dio.patch(
        '$_categoriesPath/${params.categoryId}',
        data: <String, dynamic>{'name': params.name.trim()},
      );
      return _parseCategory(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _client.dio.delete('$_categoriesPath/$categoryId');
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  TaskModel _parseTask(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected task response format.');
    }
    return TaskModel.fromJson(data);
  }

  CategoryModel _parseCategory(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected category response format.');
    }
    return CategoryModel.fromJson(data);
  }
}
