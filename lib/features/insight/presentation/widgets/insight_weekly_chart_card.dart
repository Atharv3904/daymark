import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/insight/domain/entity/daily_productivity_point_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';

class InsightWeeklyChartCard extends StatelessWidget {
  final WeeklyProductivityEntity weekly;

  const InsightWeeklyChartCard({super.key, required this.weekly});

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _rangeLabel() {
    final DateTime start = weekly.weekStart;
    final DateTime end = weekly.weekEnd;
    final String startMonth = _months[(start.month - 1).clamp(0, 11)];
    final String endMonth = _months[(end.month - 1).clamp(0, 11)];
    return '$startMonth ${start.day} – $endMonth ${end.day}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int? delta = weekly.deltaPercentage;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekly Trend',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _rangeLabel(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
              if (delta != null) _buildDeltaBadge(context, delta),
            ],
          ),
          const SizedBox(height: 18),
          if (weekly.days.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No daily breakdown available for this week.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            SizedBox(
              height: 126,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: weekly.days.map((DailyProductivityPointEntity day) {
                  final int? pct = day.completionPercentage;
                  final double factor = pct == null
                      ? 0.0
                      : (pct.clamp(0, 100) / 100.0);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            pct == null ? '-' : '$pct%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: pct == null
                                ? 4
                                : 74 * factor.clamp(0.12, 1.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: pct == null
                                  ? null
                                  : LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: <Color>[
                                        AppTheme.accentPurple.withValues(
                                          alpha: day.isProductive ? 1.0 : 0.65,
                                        ),
                                        AppTheme.accentBlue.withValues(
                                          alpha: day.isProductive ? 0.95 : 0.5,
                                        ),
                                      ],
                                    ),
                              color: pct == null
                                  ? theme.colorScheme.onSurface.withValues(
                                      alpha: 0.14,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            day.dayLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeltaBadge(BuildContext context, int delta) {
    final bool isPositive = delta >= 0;
    final Color color = isPositive
        ? AppTheme.successColor
        : AppTheme.errorColor;
    final String sign = isPositive ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: 0.16),
      ),
      child: Text(
        '$sign$delta% vs last wk',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
