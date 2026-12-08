import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';

class InsightEmptyView extends StatelessWidget {
  final VoidCallback onViewTasks;

  const InsightEmptyView({super.key, required this.onViewTasks});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accentPurple.withValues(alpha: 0.16),
            ),
            child: const Icon(
              Icons.insights_rounded,
              size: 28,
              color: AppTheme.accentPurple,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No productivity history yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Create and complete tasks to unlock streaks, weekly trends, and your activity heatmap.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodyMedium?.color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          GradientSubmitButton(label: 'Go to Tasks', onPressed: onViewTasks),
        ],
      ),
    );
  }
}
