import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/dashboard_empty_view.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/dashboard_error_view.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/dashboard_loading_skeleton.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/streak_productivity_row.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/today_progress_card.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/upcoming_tasks_card.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/weekly_summary_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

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
            child: BlocConsumer<DashboardCubit, DashboardState>(
              listener: (BuildContext context, DashboardState state) {
                if (state is DashboardError && state.dashboard != null) {
                  GlobalSnackbar.showError(
                    state.failure.message,
                    context: context,
                  );
                }
              },
              builder: (BuildContext context, DashboardState state) {
                return RefreshIndicator(
                  onRefresh: () => context.read<DashboardCubit>().refresh(),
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

  List<Widget> _buildBody(BuildContext context, DashboardState state) {
    final DashboardEntity? dashboard = state.currentDashboard;
    if (state is DashboardInitial ||
        (state is DashboardLoading && dashboard == null)) {
      return const <Widget>[DashboardLoadingSkeleton()];
    }

    if (state is DashboardError && dashboard == null) {
      return <Widget>[
        DashboardErrorView(
          message: state.failure.message,
          onRetry: () => context.read<DashboardCubit>().loadDashboard(),
        ),
      ];
    }

    if (dashboard == null) {
      return const <Widget>[DashboardLoadingSkeleton()];
    }

    return <Widget>[
      DashboardHeader(
        user: dashboard.user,
        currentLocalDate: dashboard.currentLocalDate,
        onProfileTap: () => context.go(AppRoutes.profile),
      ),
      if (state is DashboardRefreshing) ...<Widget>[
        const SizedBox(height: 10),
        const LinearProgressIndicator(minHeight: 2),
      ],
      const SizedBox(height: 16),
      if (dashboard.hasNoTasks)
        DashboardEmptyView(onViewAllTasks: () => context.go(AppRoutes.tasks))
      else ...<Widget>[
        TodayProgressCard(
          summary: dashboard.dailySummary,
          onTap: () => context.go(AppRoutes.tasks),
        ),
        const SizedBox(height: 14),
        StreakProductivityRow(
          streaks: dashboard.streaks,
          weeklySummary: dashboard.weeklySummary,
          onStreakTap: () => context.go(AppRoutes.insights),
          onWeeklyTap: () => context.go(AppRoutes.insights),
        ),
        const SizedBox(height: 14),
        WeeklySummaryCard(
          weeklySummary: dashboard.weeklySummary,
          onTap: () => context.go(AppRoutes.insights),
        ),
        const SizedBox(height: 14),
        UpcomingTasksCard(
          tasks: dashboard.upcomingTasks,
          currentLocalDate: dashboard.currentLocalDate,
          onViewAllTap: () => context.go(AppRoutes.tasks),
          onTaskTap: (_) => context.go(AppRoutes.tasks),
        ),
      ],
    ];
  }
}
