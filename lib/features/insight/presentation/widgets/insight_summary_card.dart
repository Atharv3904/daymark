import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_state.dart';

class InsightSummaryCard extends StatelessWidget {
  final ProductivityOverviewEntity overview;
  final WeeklyProductivityEntity weekly;
  final InsightPeriod selectedPeriod;

  const InsightSummaryCard({
    super.key,
    required this.overview,
    required this.weekly,
    required this.selectedPeriod,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int score = switch (selectedPeriod) {
      InsightPeriod.daily => overview.dailyCompletionPercentage,
      InsightPeriod.weekly => overview.weeklyScore,
      InsightPeriod.monthly => overview.monthlyScore,
    };
    final String title = switch (selectedPeriod) {
      InsightPeriod.daily => 'Daily Completion',
      InsightPeriod.weekly => 'Weekly Productivity Score',
      InsightPeriod.monthly => 'Monthly Productivity Score',
    };
    final String subtitle = switch (selectedPeriod) {
      InsightPeriod.daily =>
        '${overview.dailyCompletedTasks} of ${overview.dailyEligibleTasks} tasks completed',
      InsightPeriod.weekly =>
        '${weekly.completedTasks} of ${weekly.eligibleTasks} weekly tasks completed',
      InsightPeriod.monthly => 'Authoritative monthly score for current period',
    };

    final double progress = (score.clamp(0, 100)) / 100.0;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.12,
                    ),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.accentPurple,
                    ),
                  ),
                ),
                Text(
                  '$score%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
