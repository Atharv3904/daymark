import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

String? _validateSchedule({
  DateTime? startDate,
  DateTime? dueDate,
  String? startTime,
  String? endTime,
}) {
  if (startDate != null && dueDate != null) {
    final DateTime s = DateTime(startDate.year, startDate.month, startDate.day);
    final DateTime d = DateTime(dueDate.year, dueDate.month, dueDate.day);
    if (d.isBefore(s)) {
      return 'Due date must be on or after start date.';
    }
  }
  if (startTime != null && endTime != null) {
    final bool sameDate =
        (startDate == null && dueDate == null) ||
        (startDate != null &&
            dueDate != null &&
            startDate.year == dueDate.year &&
            startDate.month == dueDate.month &&
            startDate.day == dueDate.day);
    if (sameDate && endTime.compareTo(startTime) <= 0) {
      return 'End time must be after start time.';
    }
  }
  return null;
}

class GetTasksParams extends Equatable {
  final TaskStatus? status;
  final DateTime? dueDate;
  final String? categoryId;

  const GetTasksParams({this.status, this.dueDate, this.categoryId});

  @override
  List<Object?> get props => <Object?>[status, dueDate, categoryId];
}

class CreateTaskParams extends Equatable {
  final String title;
  final String? description;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? dueDate;
  final String? startTime;
  final String? endTime;
  final TaskPriority priority;

  const CreateTaskParams({
    required this.title,
    this.description,
    this.categoryId,
    this.startDate,
    this.dueDate,
    this.startTime,
    this.endTime,
    this.priority = TaskPriority.medium,
  });

  String? validate() {
    final String trimmed = title.trim();
    if (trimmed.isEmpty) {
      return 'Task title cannot be empty.';
    }
    if (trimmed.length > 200) {
      return 'Task title must be at most 200 characters.';
    }
    return _validateSchedule(
      startDate: startDate,
      dueDate: dueDate,
      startTime: startTime,
      endTime: endTime,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    title,
    description,
    categoryId,
    startDate,
    dueDate,
    startTime,
    endTime,
    priority,
  ];
}

class UpdateTaskParams extends Equatable {
  final String taskId;
  final String? title;
  final String? description;
  final bool clearDescription;
  final String? categoryId;
  final bool clearCategoryId;
  final DateTime? startDate;
  final bool clearStartDate;
  final DateTime? dueDate;
  final bool clearDueDate;
  final String? startTime;
  final bool clearStartTime;
  final String? endTime;
  final bool clearEndTime;
  final TaskPriority? priority;
  final TaskStatus? status;

  const UpdateTaskParams({
    required this.taskId,
    this.title,
    this.description,
    this.clearDescription = false,
    this.categoryId,
    this.clearCategoryId = false,
    this.startDate,
    this.clearStartDate = false,
    this.dueDate,
    this.clearDueDate = false,
    this.startTime,
    this.clearStartTime = false,
    this.endTime,
    this.clearEndTime = false,
    this.priority,
    this.status,
  });

  String? validate() {
    if (taskId.trim().isEmpty) {
      return 'Task ID is required.';
    }
    if (title != null) {
      final String trimmed = title!.trim();
      if (trimmed.isEmpty) {
        return 'Task title cannot be empty.';
      }
      if (trimmed.length > 200) {
        return 'Task title must be at most 200 characters.';
      }
    }
    return _validateSchedule(
      startDate: clearStartDate ? null : startDate,
      dueDate: clearDueDate ? null : dueDate,
      startTime: clearStartTime ? null : startTime,
      endTime: clearEndTime ? null : endTime,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    taskId,
    title,
    description,
    clearDescription,
    categoryId,
    clearCategoryId,
    startDate,
    clearStartDate,
    dueDate,
    clearDueDate,
    startTime,
    clearStartTime,
    endTime,
    clearEndTime,
    priority,
    status,
  ];
}
