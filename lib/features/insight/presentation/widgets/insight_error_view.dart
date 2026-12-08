import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/present/widgets/gradient_submit_button.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';

class InsightErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const InsightErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.errorColor.withValues(alpha: 0.15),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: AppTheme.errorColor,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Unable to load insights',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          GradientSubmitButton(label: 'Retry', onPressed: onRetry),
        ],
      ),
    );
  }
}
