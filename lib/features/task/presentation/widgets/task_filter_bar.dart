import 'package:flutter/material.dart';

import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';

class TaskFilterBar extends StatelessWidget {
  final TaskStatus? selectedStatus;
  final TaskSortOption selectedSort;
  final ValueChanged<TaskStatus?> onStatusChanged;
  final ValueChanged<TaskSortOption> onSortChanged;

  const TaskFilterBar({
    super.key,
    required this.selectedStatus,
    required this.selectedSort,
    required this.onStatusChanged,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              FilterChip(
                label: const Text('All'),
                selected: selectedStatus == null,
                onSelected: (_) => onStatusChanged(null),
              ),
              const SizedBox(width: 8),
              ...TaskStatus.values.map((TaskStatus status) {
                final String label = switch (status) {
                  TaskStatus.pending => 'Pending',
                  TaskStatus.inProgress => 'In Progress',
                  TaskStatus.completed => 'Completed',
                  TaskStatus.cancelled => 'Cancelled',
                };
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: selectedStatus == status,
                    onSelected: (_) => onStatusChanged(
                      selectedStatus == status ? null : status,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Text(
              'Sort by:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<TaskSortOption>(
              value: selectedSort,
              underline: const SizedBox.shrink(),
              items: TaskSortOption.values
                  .map(
                    (TaskSortOption opt) => DropdownMenuItem<TaskSortOption>(
                      value: opt,
                      child: Text(opt.label),
                    ),
                  )
                  .toList(),
              onChanged: (TaskSortOption? value) {
                if (value != null) onSortChanged(value);
              },
            ),
          ],
        ),
      ],
    );
  }
}
