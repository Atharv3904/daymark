import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_cubit.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_state.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_empty_view.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_error_view.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_header.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_heatmap_card.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_loading_skeleton.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_period_selector.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_streak_row.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_summary_card.dart';
import 'package:daymark_tracking/features/insight/presentation/widgets/insight_weekly_chart_card.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && context.mounted) {
      await context.read<InsightCubit>().selectDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: <Widget>[
          if (isDark) ...<Widget>[
            Positioned(
              top: -80,
              right: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[Color(0x557B3FE4), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -80,
              child: Container(
                width: 300,
                height: 300,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[Color(0x444C8DFF), Colors.transparent],
                  ),
                ),
              ),
            ),
          ] else
            Positioned(
              top: -90,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AppTheme.accentPurple.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          SafeArea(
            child: BlocConsumer<InsightCubit, InsightState>(
              listener: (BuildContext context, InsightState state) {
                if (state is InsightError && state.data != null) {
                  GlobalSnackbar.showError(
                    state.failure.message,
                    context: context,
                  );
                }
              },
              builder: (BuildContext context, InsightState state) {
                return RefreshIndicator(
                  onRefresh: () => context.read<InsightCubit>().refresh(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    children: _buildBody(context, state),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, InsightState state) {
    final InsightData? data = state.currentData;
    if (state is InsightInitial || (state is InsightLoading && data == null)) {
      return const <Widget>[InsightLoadingSkeleton()];
    }

    if (state is InsightError && data == null) {
      return <Widget>[
        InsightErrorView(
          message: state.failure.message,
          onRetry: () => context.read<InsightCubit>().loadInsights(),
        ),
      ];
    }

    if (data == null) {
      return const <Widget>[InsightLoadingSkeleton()];
    }

    final DateTime activeDate = data.selectedDate ?? data.overview.date;

    return <Widget>[
      InsightHeader(
        selectedDate: activeDate,
        timezone: data.overview.timezone,
        onPickDate: () => _pickDate(context, activeDate),
      ),
      if (state is InsightRefreshing) ...<Widget>[
        const SizedBox(height: 10),
        const LinearProgressIndicator(minHeight: 2),
      ],
      const SizedBox(height: 16),
      if (data.isEmptyHistory)
        InsightEmptyView(onViewTasks: () => context.go(AppRoutes.tasks))
      else ...<Widget>[
        InsightPeriodSelector(
          selectedPeriod: data.selectedPeriod,
          onPeriodSelected: (InsightPeriod period) =>
              context.read<InsightCubit>().selectPeriod(period),
        ),
        const SizedBox(height: 14),
        InsightSummaryCard(
          overview: data.overview,
          weekly: data.weekly,
          selectedPeriod: data.selectedPeriod,
        ),
        const SizedBox(height: 14),
        InsightStreakRow(streaks: data.streaks),
        const SizedBox(height: 14),
        InsightWeeklyChartCard(weekly: data.weekly),
        const SizedBox(height: 14),
        InsightHeatmapCard(
          heatmap: data.heatmap,
          selectedDate: activeDate,
          onSelectDate: (DateTime date) =>
              context.read<InsightCubit>().selectDate(date),
        ),
      ],
    ];
  }
}
