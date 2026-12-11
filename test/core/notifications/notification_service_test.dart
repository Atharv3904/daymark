import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:daymark_tracking/core/notifications/notification_service.dart';

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('LocalNotificationServiceImpl helpers', () {
    test('parseTimeHHmm defaults null, empty, and invalid values to 09:00', () {
      expect(LocalNotificationServiceImpl.parseTimeHHmm(null), (9, 0));
      expect(LocalNotificationServiceImpl.parseTimeHHmm(''), (9, 0));
      expect(LocalNotificationServiceImpl.parseTimeHHmm('invalid'), (9, 0));
      expect(LocalNotificationServiceImpl.parseTimeHHmm('25:00'), (9, 0));
      expect(LocalNotificationServiceImpl.parseTimeHHmm('14:75'), (9, 0));
      expect(LocalNotificationServiceImpl.parseTimeHHmm('07:30'), (7, 30));
      expect(LocalNotificationServiceImpl.parseTimeHHmm('21:05'), (21, 5));
    });

    test(
      'resolveLocation resolves valid IANA timezone and falls back safely',
      () {
        final tz.Location kolkata =
            LocalNotificationServiceImpl.resolveLocation('Asia/Kolkata');
        expect(kolkata.name, 'Asia/Kolkata');

        final tz.Location ny = LocalNotificationServiceImpl.resolveLocation(
          'America/New_York',
        );
        expect(ny.name, 'America/New_York');

        final tz.Location fallback =
            LocalNotificationServiceImpl.resolveLocation('Invalid/Timezone');
        expect(fallback.name, isNotEmpty);
      },
    );

    test('nextDailyOccurrence schedules today when time is in future and tomorrow when passed', () {
      final tz.Location location = tz.getLocation('Asia/Kolkata');
      final tz.TZDateTime morningNow = tz.TZDateTime(
        location,
        2026,
        12,
        10,
        8,
        0,
      );

      final tz.TZDateTime sameDay =
          LocalNotificationServiceImpl.nextDailyOccurrence(
            hour: 9,
            minute: 0,
            location: location,
            now: morningNow,
          );
      expect(sameDay.year, 2026);
      expect(sameDay.month, 12);
      expect(sameDay.day, 10);
      expect(sameDay.hour, 9);
      expect(sameDay.minute, 0);

      final tz.TZDateTime eveningNow = tz.TZDateTime(
        location,
        2026,
        12,
        10,
        18,
        30,
      );
      final tz.TZDateTime nextDay =
          LocalNotificationServiceImpl.nextDailyOccurrence(
            hour: 9,
            minute: 0,
            location: location,
            now: eveningNow,
          );
      expect(nextDay.year, 2026);
      expect(nextDay.month, 12);
      expect(nextDay.day, 11);
      expect(nextDay.hour, 9);
      expect(nextDay.minute, 0);
    });
  });
}
