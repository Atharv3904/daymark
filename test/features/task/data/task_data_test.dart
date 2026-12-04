import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/config/app_config.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/features/task/data/datasource/task_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/task/data/model/category_model.dart';
import 'package:daymark_tracking/features/task/data/model/task_model.dart';
import 'package:daymark_tracking/features/task/data/repository/task_repository_impl.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';

class _InMemoryTokenStorage implements TokenStorage {
  String? _accessToken = 'test-access-token';
  String? _refreshToken = 'test-refresh-token';

  @override
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
  }

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }
}

Map<String, dynamic> _sampleTaskJson({String id = 't-1'}) => <String, dynamic>{
  'id': id,
  'user_id': 'u-1',
  'category_id': 'c-1',
  'category_name': 'Work',
  'title': 'Implement Task Data',
  'description': 'Models and remote source',
  'start_date': '2026-12-04',
  'due_date': '2026-12-05',
  'start_time': '09:00:00',
  'end_time': '10:30:00',
  'priority': 'urgent',
  'status': 'pending',
  'completed_at': null,
  'created_at': '2026-12-04T05:00:00Z',
  'updated_at': '2026-12-04T05:00:00Z',
};

Map<String, dynamic> _sampleCategoryJson({String id = 'c-1'}) =>
    <String, dynamic>{
      'id': id,
      'name': 'Work',
      'is_built_in': true,
      'created_at': '2026-12-04T05:00:00Z',
      'updated_at': '2026-12-04T05:00:00Z',
    };

void main() {
  test('TaskModel & CategoryModel round-trip JSON and Entity mapping', () {
    final TaskModel taskModel = TaskModel.fromJson(_sampleTaskJson());
    final TaskEntity taskEntity = taskModel.toEntity();
    expect(taskEntity.priority, TaskPriority.urgent);
    expect(taskEntity.status, TaskStatus.pending);
    expect(taskEntity.dueDate, DateTime(2026, 12, 5));

    final TaskModel updated = taskModel.copyWith(dueDate: null, title: 'Next');
    expect(updated.dueDate, isNull);
    expect(updated.title, 'Next');
    expect(TaskModel.fromEntity(taskEntity).toJson()['priority'], 'urgent');

    final CategoryModel catModel = CategoryModel.fromJson(
      _sampleCategoryJson(),
    );
    final CategoryEntity catEntity = catModel.toEntity();
    expect(catEntity.isBuiltIn, isTrue);
    expect(CategoryModel.fromEntity(catEntity).toJson()['name'], 'Work');
  });

  test('TaskModel builds payloads with explicit nullable clear flags', () {
    final Map<String, dynamic> createPayload = TaskModel.createTaskPayload(
      CreateTaskParams(
        title: '  Ship Task  ',
        dueDate: DateTime(2026, 12, 4),
        priority: TaskPriority.high,
      ),
    );
    expect(createPayload['title'], 'Ship Task');
    expect(createPayload['due_date'], '2026-12-04');
    expect(createPayload['priority'], 'high');

    final Map<String, dynamic> patchPayload = TaskModel.updateTaskPayload(
      const UpdateTaskParams(
        taskId: 't-1',
        clearDueDate: true,
        clearCategoryId: true,
        status: TaskStatus.completed,
      ),
    );
    expect(patchPayload.containsKey('due_date'), isTrue);
    expect(patchPayload['due_date'], isNull);
    expect(patchPayload.containsKey('category_id'), isTrue);
    expect(patchPayload['category_id'], isNull);
    expect(patchPayload['status'], 'completed');
  });

  test('TaskRemoteDataSourceImpl calls FastAPI endpoints with Bearer token and maps Dio errors', () async {
    final Dio customDio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    final List<String> requests = <String>[];
    final DioClient client = DioClient(
      config: const AppConfig(baseUrl: 'https://api.example.test'),
      tokenStorage: _InMemoryTokenStorage(),
      customDio: customDio,
    );

    customDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          requests.add('${options.method} ${options.path}');
          expect(options.headers['Authorization'], 'Bearer test-access-token');

          if (options.path == '/api/v1/tasks' && options.method == 'GET') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <Map<String, dynamic>>[_sampleTaskJson()],
              ),
            );
            return;
          }
          if (options.path == '/api/v1/tasks' && options.method == 'POST') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 201,
                data: _sampleTaskJson(),
              ),
            );
            return;
          }
          if (options.path == '/api/v1/tasks/t-1' &&
              options.method == 'PATCH') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: _sampleTaskJson(),
              ),
            );
            return;
          }
          if (options.path == '/api/v1/tasks/t-1' &&
              options.method == 'DELETE') {
            handler.resolve(
              Response<dynamic>(requestOptions: options, statusCode: 204),
            );
            return;
          }
          if (options.path == '/api/v1/categories' && options.method == 'GET') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: <Map<String, dynamic>>[_sampleCategoryJson()],
              ),
            );
            return;
          }
          if (options.path == '/api/v1/categories' &&
              options.method == 'POST') {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 409,
                  data: <String, dynamic>{
                    'message': 'A category with this name already exists.',
                  },
                ),
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );

    final TaskRemoteDataSourceImpl dataSource = TaskRemoteDataSourceImpl(
      client,
    );
    final TaskRepositoryImpl repository = TaskRepositoryImpl(dataSource);

    final tasks = await repository.getTasks(const GetTasksParams());
    expect(tasks.isRight(), isTrue);

    final created = await repository.createTask(
      const CreateTaskParams(title: 'Implement Task Data'),
    );
    expect(created.isRight(), isTrue);

    final updated = await repository.updateTask(
      const UpdateTaskParams(taskId: 't-1', status: TaskStatus.completed),
    );
    expect(updated.isRight(), isTrue);

    final deleted = await repository.deleteTask('t-1');
    expect(deleted.isRight(), isTrue);

    final categories = await repository.getCategories();
    expect(categories.isRight(), isTrue);

    final dupCategory = await repository.createCategory(
      const CreateCategoryParams(name: 'Work'),
    );
    expect(
      dupCategory,
      const Left<AppFailure, CategoryEntity>(
        ValidationFailure('A category with this name already exists.'),
      ),
    );

    expect(requests, contains('GET /api/v1/tasks'));
    expect(requests, contains('POST /api/v1/tasks'));
    expect(requests, contains('PATCH /api/v1/tasks/t-1'));
    expect(requests, contains('DELETE /api/v1/tasks/t-1'));
    expect(requests, contains('GET /api/v1/categories'));
  });
}
