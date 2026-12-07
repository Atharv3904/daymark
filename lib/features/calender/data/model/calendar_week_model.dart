import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';

class CalendarWeekModel {
  final DateTime weekStart;
  final DateTime weekEnd;
  final String timezone;
  final DateTime currentLocalDate;
  final List<CalendarDaySummaryModel> days;

  const CalendarWeekModel({
    required this.weekStart,
    required this.weekEnd,
    required this.timezone,
    required this.currentLocalDate,
    required this.days,
  });

  factory CalendarWeekModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawDays =
        (json['days'] as List<dynamic>?) ?? <dynamic>[];
    return CalendarWeekModel(
      weekStart: DateTime.parse(json['week_start'] as String),
      weekEnd: DateTime.parse(json['week_end'] as String),
      timezone: (json['timezone'] as String?) ?? 'Asia/Kolkata',
      currentLocalDate: DateTime.parse(json['current_local_date'] as String),
      days: rawDays
          .whereType<Map<String, dynamic>>()
          .map(CalendarDaySummaryModel.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'week_start': formatCalendarDateOnly(weekStart),
      'week_end': formatCalendarDateOnly(weekEnd),
      'timezone': timezone,
      'current_local_date': formatCalendarDateOnly(currentLocalDate),
      'days': days.map((CalendarDaySummaryModel d) => d.toJson()).toList(),
    };
  }

  factory CalendarWeekModel.fromEntity(CalendarWeekEntity entity) {
    return CalendarWeekModel(
      weekStart: entity.weekStart,
      weekEnd: entity.weekEnd,
      timezone: entity.timezone,
      currentLocalDate: entity.currentLocalDate,
      days: entity.days.map(CalendarDaySummaryModel.fromEntity).toList(),
    );
  }

  CalendarWeekEntity toEntity() {
    return CalendarWeekEntity(
      weekStart: weekStart,
      weekEnd: weekEnd,
      timezone: timezone,
      currentLocalDate: currentLocalDate,
      days: List<CalendarDaySummaryEntity>.unmodifiable(
        days.map((CalendarDaySummaryModel d) => d.toEntity()),
      ),
    );
  }

  CalendarWeekModel copyWith({
    DateTime? weekStart,
    DateTime? weekEnd,
    String? timezone,
    DateTime? currentLocalDate,
    List<CalendarDaySummaryModel>? days,
  }) {
    return CalendarWeekModel(
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      timezone: timezone ?? this.timezone,
      currentLocalDate: currentLocalDate ?? this.currentLocalDate,
      days: days ?? this.days,
    );
  }
}
