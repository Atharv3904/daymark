import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_day_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_month_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_week_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/mark_day_completed_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/undo_manual_completion_usecase.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  final GetCalendarMonthUseCase _getCalendarMonthUseCase;
  final GetCalendarWeekUseCase _getCalendarWeekUseCase;
  final GetCalendarDayUseCase _getCalendarDayUseCase;
  final MarkDayCompletedUseCase _markDayCompletedUseCase;
  final UndoManualCompletionUseCase _undoManualCompletionUseCase;
  final DateTime? _initialNow;

  bool _isInFlight = false;
  bool _pendingRefresh = false;
  int _generation = 0;

  CalendarCubit(
    this._getCalendarMonthUseCase,
    this._getCalendarWeekUseCase,
    this._getCalendarDayUseCase,
    this._markDayCompletedUseCase,
    this._undoManualCompletionUseCase, {
    DateTime? initialNow,
  }) : _initialNow = initialNow,
       super(CalendarInitial(now: initialNow));

  Future<void> loadInitial({DateTime? initialDate}) async {
    final DateTime targetDate = normalizeCalendarDate(
      initialDate ?? state.selectedDate,
    );
    final DateTime targetMonth = DateTime(targetDate.year, targetDate.month, 1);

    await _loadForState(
      viewMode: state.viewMode,
      selectedDate: targetDate,
      focusedMonth: targetMonth,
    );
  }

  Future<void> switchView(CalendarViewMode mode) async {
    if (state.viewMode == mode && _hasDataForMode(mode)) {
      return;
    }
    await _loadForState(
      viewMode: mode,
      selectedDate: state.selectedDate,
      focusedMonth: state.focusedMonth,
    );
  }

  Future<void> selectDate(DateTime date) async {
    final DateTime normalized = normalizeCalendarDate(date);
    final DateTime targetMonth = DateTime(normalized.year, normalized.month, 1);
    await _loadForState(
      viewMode: state.viewMode,
      selectedDate: normalized,
      focusedMonth: targetMonth,
    );
  }

  Future<void> navigateMonth(int delta) async {
    final DateTime nextMonth = DateTime(
      state.focusedMonth.year,
      state.focusedMonth.month + delta,
      1,
    );
    await _loadForState(
      viewMode: state.viewMode,
      selectedDate: state.selectedDate,
      focusedMonth: nextMonth,
    );
  }

  Future<void> navigateWeek(int delta) async {
    final DateTime nextDate = normalizeCalendarDate(
      state.selectedDate.add(Duration(days: 7 * delta)),
    );
    final DateTime nextMonth = DateTime(nextDate.year, nextDate.month, 1);
    await _loadForState(
      viewMode: state.viewMode,
      selectedDate: nextDate,
      focusedMonth: nextMonth,
    );
  }

  Future<void> goToToday() async {
    await selectDate(state.currentLocalDate);
  }

  Future<void> refresh() async {
    if (_isInFlight ||
        state is CalendarLoading ||
        state is CalendarSubmitting) {
      _pendingRefresh = true;
      return;
    }
    await _loadForState(
      viewMode: state.viewMode,
      selectedDate: state.selectedDate,
      focusedMonth: state.focusedMonth,
    );
  }

  void reset() {
    _generation++;
    _pendingRefresh = false;
    _isInFlight = false;
    emit(CalendarInitial(now: _initialNow));
  }

  @override
  Future<void> close() {
    _pendingRefresh = false;
    return super.close();
  }

  Future<void> markSelectedDayCompleted() async {
    if (_isInFlight || state is CalendarSubmitting) return;

    final int requestGeneration = _generation;
    _isInFlight = true;
    emit(
      CalendarSubmitting(
        viewMode: state.viewMode,
        selectedDate: state.selectedDate,
        focusedMonth: state.focusedMonth,
        currentLocalDate: state.currentLocalDate,
        monthData: state.monthData,
        weekData: state.weekData,
        dayDetail: state.dayDetail,
      ),
    );

    final Either<AppFailure, CalendarDaySummaryEntity> result;
    try {
      result = await _markDayCompletedUseCase.execute(
        ManualDayCompletionParams(date: state.selectedDate),
      );
    } finally {
      _isInFlight = false;
    }

    if (isClosed || requestGeneration != _generation) return;

    await result.fold(
      (AppFailure failure) async {
        emit(
          CalendarError(
            failure: failure,
            viewMode: state.viewMode,
            selectedDate: state.selectedDate,
            focusedMonth: state.focusedMonth,
            currentLocalDate: state.currentLocalDate,
            monthData: state.monthData,
            weekData: state.weekData,
            dayDetail: state.dayDetail,
          ),
        );
        await _drainPendingRefresh(requestGeneration);
      },
      (_) async {
        await _loadForState(
          viewMode: state.viewMode,
          selectedDate: state.selectedDate,
          focusedMonth: state.focusedMonth,
          actionMessage: 'Day marked as manually completed.',
        );
      },
    );
  }

  Future<void> undoSelectedDayCompletion() async {
    if (_isInFlight || state is CalendarSubmitting) return;

    final int requestGeneration = _generation;
    _isInFlight = true;
    emit(
      CalendarSubmitting(
        viewMode: state.viewMode,
        selectedDate: state.selectedDate,
        focusedMonth: state.focusedMonth,
        currentLocalDate: state.currentLocalDate,
        monthData: state.monthData,
        weekData: state.weekData,
        dayDetail: state.dayDetail,
      ),
    );

    final Either<AppFailure, CalendarDaySummaryEntity> result;
    try {
      result = await _undoManualCompletionUseCase.execute(
        ManualDayCompletionParams(date: state.selectedDate),
      );
    } finally {
      _isInFlight = false;
    }

    if (isClosed || requestGeneration != _generation) return;

    await result.fold(
      (AppFailure failure) async {
        emit(
          CalendarError(
            failure: failure,
            viewMode: state.viewMode,
            selectedDate: state.selectedDate,
            focusedMonth: state.focusedMonth,
            currentLocalDate: state.currentLocalDate,
            monthData: state.monthData,
            weekData: state.weekData,
            dayDetail: state.dayDetail,
          ),
        );
        await _drainPendingRefresh(requestGeneration);
      },
      (_) async {
        await _loadForState(
          viewMode: state.viewMode,
          selectedDate: state.selectedDate,
          focusedMonth: state.focusedMonth,
          actionMessage: 'Manual completion removed.',
        );
      },
    );
  }

  bool _hasDataForMode(CalendarViewMode mode) {
    return switch (mode) {
      CalendarViewMode.month => state.monthData != null,
      CalendarViewMode.week => state.weekData != null,
      CalendarViewMode.day => state.dayDetail != null,
    };
  }

  Future<void> _loadForState({
    required CalendarViewMode viewMode,
    required DateTime selectedDate,
    required DateTime focusedMonth,
    String? actionMessage,
  }) async {
    final int requestGeneration = _generation;
    _pendingRefresh = false;
    _isInFlight = true;

    emit(
      CalendarLoading(
        viewMode: viewMode,
        selectedDate: selectedDate,
        focusedMonth: focusedMonth,
        currentLocalDate: state.currentLocalDate,
        monthData: state.monthData,
        weekData: state.weekData,
        dayDetail: state.dayDetail,
      ),
    );

    CalendarMonthEntity? monthData = state.monthData;
    CalendarWeekEntity? weekData = state.weekData;
    CalendarDayDetailEntity? dayDetail = state.dayDetail;
    DateTime currentLocalDate = state.currentLocalDate;
    AppFailure? failure;

    try {
      if (viewMode == CalendarViewMode.month) {
        final Either<AppFailure, CalendarMonthEntity> monthResult =
            await _getCalendarMonthUseCase.execute(
              GetCalendarMonthParams(
                year: focusedMonth.year,
                month: focusedMonth.month,
              ),
            );
        monthResult.fold((AppFailure f) => failure = f, (
          CalendarMonthEntity m,
        ) {
          monthData = m;
          currentLocalDate = normalizeCalendarDate(m.currentLocalDate);
        });
      } else if (viewMode == CalendarViewMode.week) {
        final Either<AppFailure, CalendarWeekEntity> weekResult =
            await _getCalendarWeekUseCase.execute(
              GetCalendarWeekParams(date: selectedDate),
            );
        weekResult.fold((AppFailure f) => failure = f, (CalendarWeekEntity w) {
          weekData = w;
          currentLocalDate = normalizeCalendarDate(w.currentLocalDate);
        });
      }

      if (failure == null) {
        final Either<AppFailure, CalendarDayDetailEntity> dayResult =
            await _getCalendarDayUseCase.execute(
              GetCalendarDayParams(date: selectedDate),
            );
        dayResult.fold((AppFailure f) => failure = f, (
          CalendarDayDetailEntity d,
        ) {
          dayDetail = d;
          currentLocalDate = normalizeCalendarDate(d.currentLocalDate);
        });
      }
    } finally {
      _isInFlight = false;
    }

    if (isClosed || requestGeneration != _generation) return;

    if (failure != null) {
      emit(
        CalendarError(
          failure: failure!,
          viewMode: viewMode,
          selectedDate: selectedDate,
          focusedMonth: focusedMonth,
          currentLocalDate: currentLocalDate,
          monthData: monthData,
          weekData: weekData,
          dayDetail: dayDetail,
        ),
      );
      await _drainPendingRefresh(requestGeneration);
      return;
    }

    emit(
      CalendarLoaded(
        viewMode: viewMode,
        selectedDate: selectedDate,
        focusedMonth: focusedMonth,
        currentLocalDate: currentLocalDate,
        monthData: monthData,
        weekData: weekData,
        dayDetail: dayDetail,
        actionMessage: actionMessage,
      ),
    );

    await _drainPendingRefresh(requestGeneration);
  }

  Future<void> _drainPendingRefresh(int requestGeneration) async {
    if (_pendingRefresh && !isClosed && requestGeneration == _generation) {
      _pendingRefresh = false;
      await _loadForState(
        viewMode: state.viewMode,
        selectedDate: state.selectedDate,
        focusedMonth: state.focusedMonth,
      );
    }
  }
}
