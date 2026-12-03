import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';

class WeeklySummaryCard extends StatelessWidget {
  final DashboardWeeklySummaryEntity weeklySummary;
  final VoidCallback onTap;

  const WeeklySummaryCard({
    super.key,
    required this.weeklySummary,
    required this.onTap,
  });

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
    final DateTime start = weeklySummary.weekStart;
    final DateTime end = weeklySummary.weekEnd;
    final String startMonth = _months[(start.month - 1).clamp(0, 11)];
    final String endMonth = _months[(end.month - 1).clamp(0, 11)];
    return '$startMonth ${start.day} – $endMonth ${end.day}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekly Summary',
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
                const Spacer(),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 122,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: weeklySummary.days.map((DashboardWeeklyDayEntity d) {
                  final int? pct = d.completionPercentage;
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
                                : 74 * factor.clamp(0.12, 1),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: pct == null
                                  ? null
                                  : LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: <Color>[
                                        AppTheme.accentPurple.withValues(
                                          alpha: d.isProductive ? 1.0 : 0.65,
                                        ),
                                        AppTheme.accentBlue.withValues(
                                          alpha: d.isProductive ? 0.95 : 0.5,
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
                            d.dayLabel,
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
      ),
    );
  }
}
