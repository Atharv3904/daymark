import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';

class UpcomingTasksCard extends StatelessWidget {
  final List<DashboardUpcomingTaskEntity> tasks;
  final DateTime currentLocalDate;
  final VoidCallback onViewAllTap;
  final ValueChanged<DashboardUpcomingTaskEntity> onTaskTap;

  const UpcomingTasksCard({
    super.key,
    required this.tasks,
    required this.currentLocalDate,
    required this.onViewAllTap,
    required this.onTaskTap,
  });

  Color _priorityColor(String priority) {
    return switch (priority) {
      'urgent' => AppTheme.errorColor,
      'high' => AppTheme.warningColor,
      'medium' => AppTheme.accentBlue,
      _ => AppTheme.successColor,
    };
  }

  String _formatSchedule(DashboardUpcomingTaskEntity task) {
    final DateTime d = task.dueDate;
    final bool isToday =
        d.year == currentLocalDate.year &&
        d.month == currentLocalDate.month &&
        d.day == currentLocalDate.day;
    final String datePart = isToday ? 'Today' : '${d.month}/${d.day}/${d.year}';
    final String? timeRaw = task.startTime ?? task.endTime;
    if (timeRaw == null || timeRaw.isEmpty) {
      return datePart;
    }
    final String hhmm = timeRaw.length >= 5 ? timeRaw.substring(0, 5) : timeRaw;
    return '$datePart, $hhmm';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Upcoming Tasks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onViewAllTap,
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No upcoming tasks scheduled.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            Column(
              children: tasks.map((DashboardUpcomingTaskEntity task) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => onTaskTap(task),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.05,
                        ),
                        border: Border.all(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.08,
                          ),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 4,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _priorityColor(task.priority),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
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
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 13,
                                      color: theme.textTheme.bodyMedium?.color,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      _formatSchedule(task),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .textTheme
                                                .bodyMedium
                                                ?.color,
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
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
