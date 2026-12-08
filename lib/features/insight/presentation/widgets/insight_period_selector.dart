import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_state.dart';

class InsightPeriodSelector extends StatelessWidget {
  final InsightPeriod selectedPeriod;
  final ValueChanged<InsightPeriod> onPeriodSelected;

  const InsightPeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodSelected,
  });

  String _labelFor(InsightPeriod period) => switch (period) {
    InsightPeriod.daily => 'Daily',
    InsightPeriod.weekly => 'Weekly',
    InsightPeriod.monthly => 'Monthly',
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GlassCard(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: InsightPeriod.values.map((InsightPeriod period) {
          final bool isSelected = period == selectedPeriod;
          return Expanded(
            child: InkWell(
              onTap: () => onPeriodSelected(period),
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: <Color>[
                            AppTheme.accentPurple,
                            AppTheme.accentBlue,
                          ],
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  _labelFor(period),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
