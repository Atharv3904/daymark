import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class TaskListItem extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;

  const TaskListItem({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
  });

  Color _priorityColor(TaskPriority priority) {
    return switch (priority) {
      TaskPriority.urgent => AppTheme.errorColor,
      TaskPriority.high => AppTheme.warningColor,
      TaskPriority.medium => AppTheme.accentBlue,
      TaskPriority.low => AppTheme.successColor,
    };
  }

  String _statusLabel(TaskStatus status) {
    return switch (status) {
      TaskStatus.pending => 'Pending',
      TaskStatus.inProgress => 'In Progress',
      TaskStatus.completed => 'Completed',
      TaskStatus.cancelled => 'Cancelled',
    };
  }

  String? _formatDate() {
    if (task.dueDate == null) return null;
    final DateTime d = task.dueDate!;
    final String datePart = '${d.month}/${d.day}/${d.year}';
    if (task.startTime == null || task.startTime!.isEmpty) return datePart;
    final String hhmm = task.startTime!.length >= 5
        ? task.startTime!.substring(0, 5)
        : task.startTime!;
    return '$datePart · $hhmm';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool canToggle = !task.isCancelled;
    final String? schedule = _formatDate();

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 4,
              height: 44,
              decoration: BoxDecoration(
                color: _priorityColor(task.priority),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Checkbox(
              value: task.isCompleted,
              onChanged: canToggle ? (_) => onToggleComplete() : null,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        _statusLabel(task.status),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (task.categoryName != null)
                        Text(
                          '· ${task.categoryName}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                      if (schedule != null)
                        Text(
                          '· $schedule',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.textTheme.bodyMedium?.color,
            ),
          ],
        ),
      ),
    );
  }
}
