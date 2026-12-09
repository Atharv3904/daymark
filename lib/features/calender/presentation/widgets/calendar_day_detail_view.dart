import 'package:flutter/material.dart';

import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_day_state_badge.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

class CalendarDayDetailView extends StatelessWidget {
  final CalendarDayDetailEntity? detail;
  final DateTime selectedDate;
  final DateTime currentLocalDate;
  final bool isSubmitting;
  final VoidCallback onMarkCompleted;
  final VoidCallback onUndoManualCompletion;
  final VoidCallback? onRetry;

  const CalendarDayDetailView({
    super.key,
    required this.detail,
    required this.selectedDate,
    required this.currentLocalDate,
    required this.isSubmitting,
    required this.onMarkCompleted,
    required this.onUndoManualCompletion,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final CalendarDayDetailEntity? current = detail;
    if (current == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No details available for this date.'),
        ),
      );
    }

    final CalendarDaySummaryEntity? summary = current.summary;
    final bool hasHistoryError =
        current.historyError != null || summary == null;
    final bool isFuture = selectedDate.isAfter(currentLocalDate);
    final bool hasScheduledTasks =
        summary != null && summary.status != CalendarDayState.noScheduledTasks;
    final bool canMarkManual =
        !hasHistoryError && !isFuture && hasScheduledTasks;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (hasHistoryError) ...<Widget>[
              _SectionErrorCard(
                key: const ValueKey<String>('calendar-history-error'),
                retryKey: const ValueKey<String>('calendar-history-retry-btn'),
                title: 'Day history unavailable',
                message:
                    current.historyError?.message ??
                    'Unable to load day summary and history right now.',
                onRetry: onRetry,
              ),
            ] else ...<Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        formatCalendarDateOnly(summary.date),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summary.isCurrentDay
                            ? 'Today (${current.timezone})'
                            : current.timezone,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  CalendarDayStateBadge(
                    status: summary.status,
                    completionSource: summary.completionSource,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: <Widget>[
                  _MetricChip(
                    label: 'Tasks',
                    value: '${summary.completedTasks}/${summary.totalTasks}',
                  ),
                  _MetricChip(
                    label: 'Progress',
                    value: summary.completionPercentage != null
                        ? '${summary.completionPercentage}%'
                        : '--',
                  ),
                  _MetricChip(
                    label: 'Source',
                    value: summary.completionSource.apiValue,
                  ),
                ],
              ),
              if (current.manualCompletionAt != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Manually completed at: ${current.manualCompletionAt!.toLocal()}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              if (summary.isManuallyCompleted)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const ValueKey<String>('calendar-undo-manual-btn'),
                    onPressed: isSubmitting ? null : onUndoManualCompletion,
                    icon: const Icon(Icons.undo),
                    label: Text(
                      isSubmitting ? 'Updating...' : 'Undo Manual Completion',
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey<String>('calendar-mark-manual-btn'),
                    onPressed: (isSubmitting || !canMarkManual)
                        ? null
                        : onMarkCompleted,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(
                      isSubmitting
                          ? 'Updating...'
                          : 'Mark Day Completed Manually',
                    ),
                  ),
                ),
            ],
            const Divider(height: 24),
            Text(
              'Scheduled Tasks',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (current.tasksError != null)
              _SectionErrorCard(
                key: const ValueKey<String>('calendar-tasks-error'),
                retryKey: const ValueKey<String>('calendar-tasks-retry-btn'),
                title: 'Unable to load scheduled tasks',
                message: current.tasksError!.message,
                onRetry: onRetry,
              )
            else if (current.tasks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No scheduled tasks for this date.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: current.tasks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (BuildContext context, int index) {
                  final TaskEntity task = current.tasks[index];
                  final bool done = task.status == TaskStatus.completed;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done
                          ? Colors.green.shade600
                          : Theme.of(context).colorScheme.outline,
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: task.startTime != null
                        ? Text(
                            '${task.startTime}${task.endTime != null ? ' - ${task.endTime}' : ''}',
                          )
                        : null,
                    trailing: Text(
                      task.priority.apiValue.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionErrorCard extends StatelessWidget {
  final Key retryKey;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _SectionErrorCard({
    super.key,
    required this.retryKey,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.error.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.error_outline, size: 18, color: scheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(message, style: Theme.of(context).textTheme.bodySmall),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: 8),
            TextButton.icon(
              key: retryKey,
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetricChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}
