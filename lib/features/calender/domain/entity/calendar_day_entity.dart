import 'package:equatable/equatable.dart';

enum CalendarDayState {
  completed('completed'),
  partial('partial'),
  pending('pending'),
  missed('missed'),
  noScheduledTasks('no_scheduled_tasks');

  final String apiValue;

  const CalendarDayState(this.apiValue);

  static CalendarDayState fromApiValue(String value) {
    return CalendarDayState.values.firstWhere(
      (CalendarDayState state) => state.apiValue == value,
      orElse: () => CalendarDayState.noScheduledTasks,
    );
  }
}

enum CalendarCompletionSource {
  none('none'),
  automatic('automatic'),
  manual('manual');

  final String apiValue;

  const CalendarCompletionSource(this.apiValue);

  static CalendarCompletionSource fromApiValue(String value) {
    return CalendarCompletionSource.values.firstWhere(
      (CalendarCompletionSource source) => source.apiValue == value,
      orElse: () => CalendarCompletionSource.none,
    );
  }
}

class CalendarDaySummaryEntity extends Equatable {
  final DateTime date;
  final CalendarDayState status;
  final int? completionPercentage;
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final bool isManuallyCompleted;
  final CalendarCompletionSource completionSource;
  final bool isCurrentDay;

  const CalendarDaySummaryEntity({
    required this.date,
    required this.status,
    this.completionPercentage,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.isManuallyCompleted,
    required this.completionSource,
    required this.isCurrentDay,
  });

  @override
  List<Object?> get props => <Object?>[
    date,
    status,
    completionPercentage,
    totalTasks,
    completedTasks,
    pendingTasks,
    overdueTasks,
    isManuallyCompleted,
    completionSource,
    isCurrentDay,
  ];
}
