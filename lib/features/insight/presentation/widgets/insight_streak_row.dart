import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';

class InsightStreakRow extends StatelessWidget {
  final StreakSummaryEntity streaks;

  const InsightStreakRow({super.key, required this.streaks});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.local_fire_department_rounded,
            iconColor: AppTheme.warningColor,
            label: 'Current Streak',
            value: '${streaks.currentStreak}d',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.emoji_events_rounded,
            iconColor: AppTheme.accentPurple,
            label: 'Longest Streak',
            value: '${streaks.longestStreak}d',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricCard(
            context,
            icon: Icons.check_circle_outline_rounded,
            iconColor: AppTheme.successColor,
            label: 'Productive Days',
            value: '${streaks.totalProductiveDays}',
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    final ThemeData theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.textTheme.bodyMedium?.color,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
