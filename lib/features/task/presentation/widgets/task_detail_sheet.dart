import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class TaskDetailSheet extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onEdit;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  const TaskDetailSheet({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onToggleComplete,
    required this.onDelete,
  });

  String _formatDate(DateTime? d) {
    if (d == null) return 'Not set';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Delete "${task.title}"? This removes the task from your active task lists and Dashboard calculations, while retaining its record in PostgreSQL through soft deletion.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool canToggle = !task.isCancelled;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            task.title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (task.description != null &&
              task.description!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(task.description!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Chip(label: Text('Status: ${task.status.apiValue}')),
              Chip(label: Text('Priority: ${task.priority.apiValue}')),
              if (task.categoryName != null)
                Chip(label: Text('Category: ${task.categoryName}')),
              Chip(label: Text('Start: ${_formatDate(task.startDate)}')),
              Chip(label: Text('Due: ${_formatDate(task.dueDate)}')),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              if (canToggle)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onToggleComplete,
                    icon: Icon(
                      task.isCompleted
                          ? Icons.replay_rounded
                          : Icons.check_circle_outline_rounded,
                    ),
                    label: Text(task.isCompleted ? 'Reopen' : 'Complete'),
                  ),
                ),
              if (canToggle) const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.errorColor,
                ),
                tooltip: 'Delete Task',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
