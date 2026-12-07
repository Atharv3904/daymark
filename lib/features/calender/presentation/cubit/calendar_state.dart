import 'package:equatable/equatable.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';

enum CalendarViewMode { month, week, day }

DateTime normalizeCalendarDate(DateTime date) =>
    DateTime(date.year, date.month, date.day);

sealed class CalendarState extends Equatable {
  final CalendarViewMode viewMode;
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final DateTime currentLocalDate;
  final CalendarMonthEntity? monthData;
  final CalendarWeekEntity? weekData;
  final CalendarDayDetailEntity? dayDetail;

  const CalendarState({
    required this.viewMode,
    required this.selectedDate,
    required this.focusedMonth,
    required this.currentLocalDate,
    this.monthData,
    this.weekData,
    this.dayDetail,
  });

  @override
  List<Object?> get props => <Object?>[
    viewMode,
    selectedDate,
    focusedMonth,
    currentLocalDate,
    monthData,
    weekData,
    dayDetail,
  ];
}

final class CalendarInitial extends CalendarState {
  CalendarInitial({DateTime? now})
    : super(
        viewMode: CalendarViewMode.month,
        selectedDate: normalizeCalendarDate(now ?? DateTime.now()),
        focusedMonth: DateTime(
          (now ?? DateTime.now()).year,
          (now ?? DateTime.now()).month,
          1,
        ),
        currentLocalDate: normalizeCalendarDate(now ?? DateTime.now()),
      );
}

final class CalendarLoading extends CalendarState {
  const CalendarLoading({
    required super.viewMode,
    required super.selectedDate,
    required super.focusedMonth,
    required super.currentLocalDate,
    super.monthData,
    super.weekData,
    super.dayDetail,
  });
}

final class CalendarLoaded extends CalendarState {
  final String? actionMessage;

  const CalendarLoaded({
    required super.viewMode,
    required super.selectedDate,
    required super.focusedMonth,
    required super.currentLocalDate,
    super.monthData,
    super.weekData,
    super.dayDetail,
    this.actionMessage,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, actionMessage];
}

final class CalendarSubmitting extends CalendarState {
  const CalendarSubmitting({
    required super.viewMode,
    required super.selectedDate,
    required super.focusedMonth,
    required super.currentLocalDate,
    super.monthData,
    super.weekData,
    super.dayDetail,
  });
}

final class CalendarError extends CalendarState {
  final AppFailure failure;

  const CalendarError({
    required this.failure,
    required super.viewMode,
    required super.selectedDate,
    required super.focusedMonth,
    required super.currentLocalDate,
    super.monthData,
    super.weekData,
    super.dayDetail,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, failure];
}
