import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';

class InsightHeatmapCard extends StatelessWidget {
  final List<HeatmapDayEntity> heatmap;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  const InsightHeatmapCard({
    super.key,
    required this.heatmap,
    required this.selectedDate,
    required this.onSelectDate,
  });

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Color _cellColor(BuildContext context, HeatmapDayEntity day) {
    final ThemeData theme = Theme.of(context);
    final int? pct = day.completionPercentage;
    if (pct == null || day.eligibleTasks == 0) {
      return theme.colorScheme.onSurface.withValues(alpha: 0.08);
    }
    if (day.isProductive) {
      if (pct >= 90) {
        return AppTheme.accentPurple;
      }
      return AppTheme.accentPurple.withValues(alpha: 0.72);
    }
    if (pct > 0) {
      return AppTheme.accentBlue.withValues(alpha: 0.42);
    }
    return theme.colorScheme.onSurface.withValues(alpha: 0.14);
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
                'Activity Heatmap',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '${heatmap.length} days',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (heatmap.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No historical heatmap data yet.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else ...<Widget>[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: heatmap.map((HeatmapDayEntity day) {
                final bool isSelected = _isSameDay(day.date, selectedDate);
                final String pctLabel = day.completionPercentage == null
                    ? 'No tasks'
                    : '${day.completionPercentage}%';
                return Tooltip(
                  message:
                      '${day.date.year}-${day.date.month.toString().padLeft(2, '0')}-${day.date.day.toString().padLeft(2, '0')}: $pctLabel',
                  child: InkWell(
                    key: ValueKey<String>(
                      'heatmap_day_${day.date.year}_${day.date.month}_${day.date.day}',
                    ),
                    onTap: () => onSelectDate(day.date),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: _cellColor(context, day),
                        border: isSelected
                            ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 2,
                              )
                            : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text('Less', style: theme.textTheme.labelSmall),
                const SizedBox(width: 6),
                _legendBox(theme.colorScheme.onSurface.withValues(alpha: 0.1)),
                const SizedBox(width: 4),
                _legendBox(AppTheme.accentBlue.withValues(alpha: 0.42)),
                const SizedBox(width: 4),
                _legendBox(AppTheme.accentPurple.withValues(alpha: 0.72)),
                const SizedBox(width: 4),
                _legendBox(AppTheme.accentPurple),
                const SizedBox(width: 6),
                Text('More', style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _legendBox(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
