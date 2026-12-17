import 'package:flutter_test/flutter_test.dart';
import 'package:mitsuri_diary/services/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz_data.initializeTimeZones();

  test('entry reminder ids never collide with the daily reminder id', () {
    for (var i = 0; i < 20000; i++) {
      expect(reminderIdFor('$i'), isNot(dailyReminderId));
    }
  });

  group('nextInstanceOf', () {
    final kyiv = tz.getLocation('Europe/Kyiv');

    test('later today', () {
      final now = tz.TZDateTime(kyiv, 2026, 12, 17, 18, 0);
      expect(nextInstanceOf(21, 0, now), tz.TZDateTime(kyiv, 2026, 12, 17, 21, 0));
    });

    test('already passed → tomorrow', () {
      final now = tz.TZDateTime(kyiv, 2026, 12, 17, 21, 0);
      expect(nextInstanceOf(21, 0, now), tz.TZDateTime(kyiv, 2026, 12, 18, 21, 0));
    });

    test('rolls over month end', () {
      final now = tz.TZDateTime(kyiv, 2026, 12, 31, 23, 30);
      expect(nextInstanceOf(9, 15, now), tz.TZDateTime(kyiv, 2027, 1, 1, 9, 15));
    });
  });
}
