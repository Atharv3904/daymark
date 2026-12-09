import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/features/calender/data/model/calendar_day_detail_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_day_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_month_model.dart';
import 'package:daymark_tracking/features/calender/data/model/calendar_week_model.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';

Map<String, dynamic> _sampleDayJson({
  String date = '2026-12-07',
  String status = 'completed',
  int? completionPercentage = 100,
  bool isManuallyCompleted = true,
  String completionSource = 'manual',
}) => <String, dynamic>{
  'date': date,
  'status': status,
  'completion_percentage': completionPercentage,
  'total_tasks': 2,
  'completed_tasks': 2,
  'pending_tasks': 0,
  'overdue_tasks': 0,
  'is_manually_completed': isManuallyCompleted,
  'completion_source': completionSource,
  'is_current_day': true,
};

Map<String, dynamic> _sampleTaskJson() => <String, dynamic>{
  'id': 'task-1',
  'user_id': 'user-1',
  'category_id': null,
  'category_name': null,
  'title': 'Calendar task',
  'description': null,
  'start_date': '2026-12-07',
  'due_date': '2026-12-07',
  'start_time': '09:00:00',
  'end_time': '10:00:00',
  'priority': 'high',
  'status': 'completed',
  'completed_at': '2026-12-07T10:00:00Z',
  'created_at': '2026-12-07T08:00:00Z',
  'updated_at': '2026-12-07T10:00:00Z',
};

void main() {
  test(
    'CalendarDayState and CalendarCompletionSource map API values safely',
    () {
      expect(
        CalendarDayState.fromApiValue('completed'),
        CalendarDayState.completed,
      );
      expect(
        CalendarDayState.fromApiValue('partial'),
        CalendarDayState.partial,
      );
      expect(
        CalendarDayState.fromApiValue('pending'),
        CalendarDayState.pending,
      );
      expect(CalendarDayState.fromApiValue('missed'), CalendarDayState.missed);
      expect(
        CalendarDayState.fromApiValue('no_scheduled_tasks'),
        CalendarDayState.noScheduledTasks,
      );
      expect(
        CalendarDayState.fromApiValue('unknown'),
        CalendarDayState.noScheduledTasks,
      );

      expect(
        CalendarCompletionSource.fromApiValue('manual'),
        CalendarCompletionSource.manual,
      );
      expect(
        CalendarCompletionSource.fromApiValue('automatic'),
        CalendarCompletionSource.automatic,
      );
      expect(
        CalendarCompletionSource.fromApiValue('none'),
        CalendarCompletionSource.none,
      );
      expect(
        CalendarCompletionSource.fromApiValue('unknown'),
        CalendarCompletionSource.none,
      );
    },
  );

  test(
    'CalendarDaySummaryModel round-trips JSON, Entity, and nullable copyWith',
    () {
      final CalendarDaySummaryModel model = CalendarDaySummaryModel.fromJson(
        _sampleDayJson(),
      );
      final CalendarDaySummaryEntity entity = model.toEntity();

      expect(entity.status, CalendarDayState.completed);
      expect(entity.completionSource, CalendarCompletionSource.manual);
      expect(entity.isManuallyCompleted, isTrue);
      expect(model.toJson()['date'], '2026-12-07');

      final CalendarDaySummaryModel cleared = model.copyWith(
        completionPercentage: null,
        status: CalendarDayState.noScheduledTasks,
        completionSource: CalendarCompletionSource.none,
      );
      expect(cleared.completionPercentage, isNull);
      expect(cleared.status, CalendarDayState.noScheduledTasks);

      final CalendarDaySummaryEntity fromModel =
          CalendarDaySummaryModel.fromEntity(entity).toEntity();
      expect(fromModel, equals(entity));
    },
  );

  test(
    'CalendarMonthModel & CalendarWeekModel handle days and empty collections',
    () {
      final CalendarMonthModel monthModel = CalendarMonthModel.fromJson(
        <String, dynamic>{
          'year': 2026,
          'month': 12,
          'timezone': 'Asia/Kolkata',
          'current_local_date': '2026-12-07',
          'days': <Map<String, dynamic>>[
            _sampleDayJson(),
            _sampleDayJson(
              date: '2026-12-08',
              status: 'no_scheduled_tasks',
              completionPercentage: null,
              isManuallyCompleted: false,
              completionSource: 'none',
            ),
          ],
        },
      );
      final CalendarMonthEntity monthEntity = monthModel.toEntity();
      expect(monthEntity.days.length, 2);
      expect(monthEntity.days[1].completionPercentage, isNull);
      expect(
        CalendarMonthModel.fromEntity(monthEntity)
            .toJson()['current_local_date'],
        '2026-12-07',
      );
      expect(
        CalendarMonthModel.fromEntity(monthEntity).toEntity(),
        equals(monthEntity),
      );

      final CalendarWeekModel emptyWeek = CalendarWeekModel.fromJson(
        <String, dynamic>{
          'week_start': '2026-12-07',
          'week_end': '2026-12-13',
          'timezone': 'Asia/Kolkata',
          'current_local_date': '2026-12-07',
          'days': null,
        },
      );
      final CalendarWeekEntity weekEntity = emptyWeek.toEntity();
      expect(weekEntity.days, isEmpty);
      expect(
        CalendarWeekModel.fromEntity(weekEntity).toJson()['week_end'],
        '2026-12-13',
      );
    },
  );

  test('CalendarDayDetailModel reuses TaskModel/TaskEntity and handles null manualCompletionAt', () {
    final CalendarDayDetailModel detailModel = CalendarDayDetailModel.fromJson(
      <String, dynamic>{
        'summary': _sampleDayJson(),
        'timezone': 'Asia/Kolkata',
        'current_local_date': '2026-12-07',
        'tasks': <Map<String, dynamic>>[_sampleTaskJson()],
        'manual_completion_at': '2026-12-07T11:00:00Z',
      },
    );
    final CalendarDayDetailEntity detailEntity = detailModel.toEntity();
    expect(detailEntity.tasks.single.priority, TaskPriority.high);
    expect(detailEntity.manualCompletionAt, isNotNull);

    final CalendarDayDetailModel cleared = detailModel.copyWith(
      manualCompletionAt: null,
      tasks: const [],
    );
    expect(cleared.manualCompletionAt, isNull);
    expect(cleared.tasks, isEmpty);
    expect(
      CalendarDayDetailModel.fromEntity(detailEntity).toEntity(),
      equals(detailEntity),
    );
  });

  test('CalendarDayDetailModel handles partial-failure summary null, history_error, and tasks_error', () {
    final CalendarDayDetailModel histFailModel =
        CalendarDayDetailModel.fromJson(<String, dynamic>{
          'summary': null,
          'timezone': 'Asia/Kolkata',
          'current_local_date': '2026-12-07',
          'tasks': <Map<String, dynamic>>[_sampleTaskJson()],
          'manual_completion_at': null,
          'history_error': <String, dynamic>{
            'code': 'CALENDAR_HISTORY_UNAVAILABLE',
            'message': 'History unavailable',
          },
          'tasks_error': null,
        });
    final CalendarDayDetailEntity histFailEntity = histFailModel.toEntity();
    expect(histFailEntity.summary, isNull);
    expect(histFailEntity.historyError?.code, 'CALENDAR_HISTORY_UNAVAILABLE');
    expect(histFailEntity.tasksError, isNull);
    expect(histFailEntity.tasks.length, 1);
    expect(
      CalendarDayDetailModel.fromEntity(histFailEntity).toEntity(),
      equals(histFailEntity),
    );

    final CalendarDayDetailModel cleared = histFailModel.copyWith(
      summary: null,
      historyError: null,
      tasksError: const CalendarSectionErrorModel(
        code: 'CALENDAR_TASKS_UNAVAILABLE',
        message: 'Tasks unavailable',
      ),
    );
    expect(cleared.summary, isNull);
    expect(cleared.historyError, isNull);
    expect(cleared.tasksError?.code, 'CALENDAR_TASKS_UNAVAILABLE');
  });
}
