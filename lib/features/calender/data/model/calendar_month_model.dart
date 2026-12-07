import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';

class CalendarMonthModel {
  final int year;
  final int month;
  final String timezone;
  final DateTime currentLocalDate;
  final List<CalendarDaySummaryModel> days;

  const CalendarMonthModel({
    required this.year,
    required this.month,
    required this.timezone,
    required this.currentLocalDate,
    required this.days,
  });

  factory CalendarMonthModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawDays =
        (json['days'] as List<dynamic>?) ?? <dynamic>[];
    return CalendarMonthModel(
      year: (json['year'] as num).toInt(),
      month: (json['month'] as num).toInt(),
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
      'year': year,
      'month': month,
      'timezone': timezone,
      'current_local_date': formatCalendarDateOnly(currentLocalDate),
      'days': days.map((CalendarDaySummaryModel d) => d.toJson()).toList(),
    };
  }

  factory CalendarMonthModel.fromEntity(CalendarMonthEntity entity) {
    return CalendarMonthModel(
      year: entity.year,
      month: entity.month,
      timezone: entity.timezone,
      currentLocalDate: entity.currentLocalDate,
      days: entity.days.map(CalendarDaySummaryModel.fromEntity).toList(),
    );
  }

  CalendarMonthEntity toEntity() {
    return CalendarMonthEntity(
      year: year,
      month: month,
      timezone: timezone,
      currentLocalDate: currentLocalDate,
      days: List<CalendarDaySummaryEntity>.unmodifiable(
        days.map((CalendarDaySummaryModel d) => d.toEntity()),
      ),
    );
  }

  CalendarMonthModel copyWith({
    int? year,
    int? month,
    String? timezone,
    DateTime? currentLocalDate,
    List<CalendarDaySummaryModel>? days,
  }) {
    return CalendarMonthModel(
      year: year ?? this.year,
      month: month ?? this.month,
      timezone: timezone ?? this.timezone,
      currentLocalDate: currentLocalDate ?? this.currentLocalDate,
      days: days ?? this.days,
    );
  }
}
