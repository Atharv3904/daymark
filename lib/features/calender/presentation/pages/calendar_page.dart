import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_cubit.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_state.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_day_detail_view.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_month_view.dart';
import 'package:daymark_tracking/features/calender/presentation/widgets/calendar_week_view.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  static const List<String> _monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('calendar-today-btn'),
            onPressed: () => context.read<CalendarCubit>().goToToday(),
            child: const Text('Today'),
          ),
          IconButton(
            key: const ValueKey<String>('calendar-refresh-btn'),
            tooltip: 'Refresh',
            onPressed: () => context.read<CalendarCubit>().refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocConsumer<CalendarCubit, CalendarState>(
        listener: (BuildContext context, CalendarState state) {
          if (state is CalendarLoaded && state.actionMessage != null) {
            GlobalSnackbar.showSuccess(state.actionMessage!, context: context);
          } else if (state is CalendarError) {
            GlobalSnackbar.showError(state.failure.message, context: context);
          }
        },
        builder: (BuildContext context, CalendarState state) {
          final CalendarCubit cubit = context.read<CalendarCubit>();
          final bool isLoading = state is CalendarLoading;
          final bool isSubmitting = state is CalendarSubmitting;
          final bool hasAnyData =
              state.monthData != null ||
              state.weekData != null ||
              state.dayDetail != null;

          if (isLoading && !hasAnyData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CalendarError && !hasAnyData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.failure.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const ValueKey<String>('calendar-retry-btn'),
                      onPressed: cubit.refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: cubit.refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                SegmentedButton<CalendarViewMode>(
                  segments: const <ButtonSegment<CalendarViewMode>>[
                    ButtonSegment<CalendarViewMode>(
                      value: CalendarViewMode.month,
                      label: Text('Month'),
                    ),
                    ButtonSegment<CalendarViewMode>(
                      value: CalendarViewMode.week,
                      label: Text('Week'),
                    ),
                    ButtonSegment<CalendarViewMode>(
                      value: CalendarViewMode.day,
                      label: Text('Day'),
                    ),
                  ],
                  selected: <CalendarViewMode>{state.viewMode},
                  onSelectionChanged: (Set<CalendarViewMode> selection) {
                    if (selection.isNotEmpty) {
                      cubit.switchView(selection.first);
                    }
                  },
                ),
                const SizedBox(height: 12),
                if (state.viewMode != CalendarViewMode.day)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      IconButton(
                        key: const ValueKey<String>('calendar-prev-btn'),
                        onPressed: () =>
                            state.viewMode == CalendarViewMode.month
                            ? cubit.navigateMonth(-1)
                            : cubit.navigateWeek(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        '${_monthNames[state.focusedMonth.month - 1]} ${state.focusedMonth.year}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        key: const ValueKey<String>('calendar-next-btn'),
                        onPressed: () =>
                            state.viewMode == CalendarViewMode.month
                            ? cubit.navigateMonth(1)
                            : cubit.navigateWeek(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                if (isLoading) const LinearProgressIndicator(),
                if (state is CalendarError)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: MaterialBanner(
                      content: Text(state.failure.message),
                      actions: <Widget>[
                        TextButton(
                          onPressed: cubit.refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                if (state.viewMode == CalendarViewMode.month) ...<Widget>[
                  CalendarMonthView(
                    focusedMonth: state.focusedMonth,
                    selectedDate: state.selectedDate,
                    currentLocalDate: state.currentLocalDate,
                    monthData: state.monthData,
                    onSelectDate: cubit.selectDate,
                  ),
                  const SizedBox(height: 16),
                ] else if (state.viewMode == CalendarViewMode.week) ...<Widget>[
                  CalendarWeekView(
                    selectedDate: state.selectedDate,
                    currentLocalDate: state.currentLocalDate,
                    weekData: state.weekData,
                    onSelectDate: cubit.selectDate,
                  ),
                  const SizedBox(height: 16),
                ],
                CalendarDayDetailView(
                  detail: state.dayDetail,
                  selectedDate: state.selectedDate,
                  currentLocalDate: state.currentLocalDate,
                  isSubmitting: isSubmitting,
                  onMarkCompleted: cubit.markSelectedDayCompleted,
                  onUndoManualCompletion: cubit.undoSelectedDayCompletion,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
