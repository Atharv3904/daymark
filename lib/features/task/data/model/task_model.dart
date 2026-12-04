import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';

const Object _sentinel = Object();

String _formatDateOnly(DateTime date) {
  final String y = date.year.toString().padLeft(4, '0');
  final String m = date.month.toString().padLeft(2, '0');
  final String d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class TaskModel {
  final String id;
  final String userId;
  final String? categoryId;
  final String? categoryName;
  final String title;
  final String? description;
  final DateTime? startDate;
  final DateTime? dueDate;
  final String? startTime;
  final String? endTime;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    required this.userId,
    this.categoryId,
    this.categoryName,
    required this.title,
    this.description,
    this.startDate,
    this.dueDate,
    this.startTime,
    this.endTime,
    required this.priority,
    required this.status,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final String? rawStartDate = json['start_date'] as String?;
    final String? rawDueDate = json['due_date'] as String?;
    final String? rawCompletedAt = json['completed_at'] as String?;

    return TaskModel(
      id: (json['id'] as String?) ?? '',
      userId: (json['user_id'] as String?) ?? '',
      categoryId: json['category_id'] as String?,
      categoryName: json['category_name'] as String?,
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      startDate: rawStartDate != null ? DateTime.parse(rawStartDate) : null,
      dueDate: rawDueDate != null ? DateTime.parse(rawDueDate) : null,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      priority: TaskPriority.fromApiValue(
        (json['priority'] as String?) ?? 'medium',
      ),
      status: TaskStatus.fromApiValue((json['status'] as String?) ?? 'pending'),
      completedAt: rawCompletedAt != null
          ? DateTime.parse(rawCompletedAt)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'category_name': categoryName,
      'title': title,
      'description': description,
      'start_date': startDate != null ? _formatDateOnly(startDate!) : null,
      'due_date': dueDate != null ? _formatDateOnly(dueDate!) : null,
      'start_time': startTime,
      'end_time': endTime,
      'priority': priority.apiValue,
      'status': status.apiValue,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      userId: entity.userId,
      categoryId: entity.categoryId,
      categoryName: entity.categoryName,
      title: entity.title,
      description: entity.description,
      startDate: entity.startDate,
      dueDate: entity.dueDate,
      startTime: entity.startTime,
      endTime: entity.endTime,
      priority: entity.priority,
      status: entity.status,
      completedAt: entity.completedAt,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      userId: userId,
      categoryId: categoryId,
      categoryName: categoryName,
      title: title,
      description: description,
      startDate: startDate,
      dueDate: dueDate,
      startTime: startTime,
      endTime: endTime,
      priority: priority,
      status: status,
      completedAt: completedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  TaskModel copyWith({
    String? id,
    String? userId,
    Object? categoryId = _sentinel,
    Object? categoryName = _sentinel,
    String? title,
    Object? description = _sentinel,
    Object? startDate = _sentinel,
    Object? dueDate = _sentinel,
    Object? startTime = _sentinel,
    Object? endTime = _sentinel,
    TaskPriority? priority,
    TaskStatus? status,
    Object? completedAt = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: identical(categoryId, _sentinel)
          ? this.categoryId
          : categoryId as String?,
      categoryName: identical(categoryName, _sentinel)
          ? this.categoryName
          : categoryName as String?,
      title: title ?? this.title,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      startDate: identical(startDate, _sentinel)
          ? this.startDate
          : startDate as DateTime?,
      dueDate: identical(dueDate, _sentinel)
          ? this.dueDate
          : dueDate as DateTime?,
      startTime: identical(startTime, _sentinel)
          ? this.startTime
          : startTime as String?,
      endTime: identical(endTime, _sentinel)
          ? this.endTime
          : endTime as String?,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      completedAt: identical(completedAt, _sentinel)
          ? this.completedAt
          : completedAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static Map<String, dynamic> getTasksQuery(GetTasksParams params) {
    final Map<String, dynamic> query = <String, dynamic>{};
    if (params.status != null) {
      query['status'] = params.status!.apiValue;
    }
    if (params.dueDate != null) {
      query['due_date'] = _formatDateOnly(params.dueDate!);
    }
    if (params.categoryId != null) {
      query['category_id'] = params.categoryId;
    }
    return query;
  }

  static Map<String, dynamic> createTaskPayload(CreateTaskParams params) {
    final Map<String, dynamic> body = <String, dynamic>{
      'title': params.title.trim(),
      'priority': params.priority.apiValue,
    };
    if (params.description != null) {
      body['description'] = params.description;
    }
    if (params.categoryId != null) {
      body['category_id'] = params.categoryId;
    }
    if (params.startDate != null) {
      body['start_date'] = _formatDateOnly(params.startDate!);
    }
    if (params.dueDate != null) {
      body['due_date'] = _formatDateOnly(params.dueDate!);
    }
    if (params.startTime != null) {
      body['start_time'] = params.startTime;
    }
    if (params.endTime != null) {
      body['end_time'] = params.endTime;
    }
    return body;
  }

  static Map<String, dynamic> updateTaskPayload(UpdateTaskParams params) {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (params.title != null) {
      body['title'] = params.title!.trim();
    }
    if (params.clearDescription) {
      body['description'] = null;
    } else if (params.description != null) {
      body['description'] = params.description;
    }
    if (params.clearCategoryId) {
      body['category_id'] = null;
    } else if (params.categoryId != null) {
      body['category_id'] = params.categoryId;
    }
    if (params.clearStartDate) {
      body['start_date'] = null;
    } else if (params.startDate != null) {
      body['start_date'] = _formatDateOnly(params.startDate!);
    }
    if (params.clearDueDate) {
      body['due_date'] = null;
    } else if (params.dueDate != null) {
      body['due_date'] = _formatDateOnly(params.dueDate!);
    }
    if (params.clearStartTime) {
      body['start_time'] = null;
    } else if (params.startTime != null) {
      body['start_time'] = params.startTime;
    }
    if (params.clearEndTime) {
      body['end_time'] = null;
    } else if (params.endTime != null) {
      body['end_time'] = params.endTime;
    }
    if (params.priority != null) {
      body['priority'] = params.priority!.apiValue;
    }
    if (params.status != null) {
      body['status'] = params.status!.apiValue;
    }
    return body;
  }
}
