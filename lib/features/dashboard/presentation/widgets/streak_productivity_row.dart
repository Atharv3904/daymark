import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';

class StreakProductivityRow extends StatelessWidget {
  final DashboardStreakEntity streaks;
  final DashboardWeeklySummaryEntity weeklySummary;
  final VoidCallback onStreakTap;
  final VoidCallback onWeeklyTap;

  const StreakProductivityRow({
    super.key,
    required this.streaks,
    required this.weeklySummary,
    required this.onStreakTap,
    required this.onWeeklyTap,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int? delta = weeklySummary.deltaPercentage;
    final String streakSubtext = streaks.currentStreak > 0
        ? 'Keep it up!'
        : 'Complete 80%+ today!';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: onStreakTap,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppTheme.warningColor,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Current Streak',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${streaks.currentStreak} Days',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    streakSubtext,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: onWeeklyTap,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.bar_chart_rounded,
                        color: theme.colorScheme.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Weekly Productivity',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${weeklySummary.completionPercentage}%',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    delta == null
                        ? '${weeklySummary.completedTasks}/${weeklySummary.eligibleTasks} tasks'
                        : '${delta >= 0 ? '+' : ''}$delta% vs last week',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: delta != null && delta >= 0
                          ? AppTheme.successColor
                          : theme.textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
