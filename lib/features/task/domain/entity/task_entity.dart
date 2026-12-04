import 'package:equatable/equatable.dart';

enum TaskPriority {
  low('low', 1),
  medium('medium', 2),
  high('high', 3),
  urgent('urgent', 4);

  final String apiValue;
  final int rank;

  const TaskPriority(this.apiValue, this.rank);

  static TaskPriority fromApiValue(String value) {
    return TaskPriority.values.firstWhere(
      (TaskPriority p) => p.apiValue == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

enum TaskStatus {
  pending('pending'),
  inProgress('in_progress'),
  completed('completed'),
  cancelled('cancelled');

  final String apiValue;

  const TaskStatus(this.apiValue);

  static TaskStatus fromApiValue(String value) {
    return TaskStatus.values.firstWhere(
      (TaskStatus s) => s.apiValue == value,
      orElse: () => TaskStatus.pending,
    );
  }

  /// Authoritative transition matrix (TASK-BR-04):
  /// - pending <-> in_progress
  /// - pending / in_progress -> completed | cancelled
  /// - completed -> pending (reopen)
  /// - cancelled is terminal
  bool canTransitionTo(TaskStatus next) {
    if (this == next) return true;
    return switch (this) {
      TaskStatus.pending =>
        next == TaskStatus.inProgress ||
            next == TaskStatus.completed ||
            next == TaskStatus.cancelled,
      TaskStatus.inProgress =>
        next == TaskStatus.pending ||
            next == TaskStatus.completed ||
            next == TaskStatus.cancelled,
      TaskStatus.completed => next == TaskStatus.pending,
      TaskStatus.cancelled => false,
    };
  }
}

class TaskEntity extends Equatable {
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

  const TaskEntity({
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

  bool get isCompleted => status == TaskStatus.completed;
  bool get isCancelled => status == TaskStatus.cancelled;
  bool get isActive =>
      status == TaskStatus.pending || status == TaskStatus.inProgress;

  @override
  List<Object?> get props => <Object?>[
    id,
    userId,
    categoryId,
    categoryName,
    title,
    description,
    startDate,
    dueDate,
    startTime,
    endTime,
    priority,
    status,
    completedAt,
    createdAt,
    updatedAt,
  ];
}
