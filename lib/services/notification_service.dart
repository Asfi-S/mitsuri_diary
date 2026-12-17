import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/diary_entry.dart';
import 'settings_memory.dart';

final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();

const _channelId = 'reminders';
const _channelName = 'Diary Reminders';

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: 'Нагадування у Mitsuri Diary',
    importance: Importance.max,
    priority: Priority.high,
  ),
  iOS: DarwinNotificationDetails(),
);

/// Ініціалізація часового поясу та плагіна сповіщень.
/// Дозвіл тут НЕ запитується — лише коли користувач ставить нагадування.
Future<void> initNotifications() async {
  // 🌍 Системний часовий пояс (а не захардкожений Kyiv)
  tz_data.initializeTimeZones();
  try {
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
  } catch (e) {
    debugPrint("⚠ Timezone detection failed ($e), using Europe/Kyiv");
    tz.setLocalLocation(tz.getLocation('Europe/Kyiv'));
  }

  // 🔔 Плагін (Android + iOS)
  const initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
  );
  await notifications.initialize(initSettings);

  await notifications
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: 'Нагадування Mitsuri Diary',
          importance: Importance.max,
        ),
      );
}

/// Запитує дозвіл на сповіщення (Android 13+ / iOS). Повертає true, якщо дозволено.
/// Якщо дозвіл уже надано або відхилено назавжди — діалог не показується.
Future<bool> ensureNotificationPermission() async {
  try {
    final android = notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }
    final ios = notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
  } catch (e) {
    debugPrint("⚠ Notification permission request failed: $e");
  }
  return true;
}

/// Зарезервований ID щоденного нагадування «запиши день».
const dailyReminderId = 0x7FFFFFFF;

/// Стабільний ID нагадування для запису (FNV-1a 32-bit від luminId).
/// Однаковий між запусками, тож нагадування можна оновити або скасувати.
/// Ніколи не збігається з [dailyReminderId].
int reminderIdFor(String luminId) {
  var hash = 0x811c9dc5;
  for (final unit in luminId.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final id = hash & 0x7FFFFFFF;
  return id == dailyReminderId ? id - 1 : id;
}

/// Ставить сповіщення з fallback на неточний будильник (Android 14+ може
/// забороняти точні). [repeatDaily] — повторювати щодня в той самий час.
Future<void> _zoned(
  int id,
  String title,
  String body,
  tz.TZDateTime date, {
  String? payload,
  bool repeatDaily = false,
}) async {
  final android = notifications.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  final canExact = await android?.canScheduleExactNotifications() ?? true;

  Future<void> schedule(AndroidScheduleMode mode) => notifications.zonedSchedule(
        id,
        title,
        body,
        date,
        _details,
        payload: payload,
        androidScheduleMode: mode,
        matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

  try {
    await schedule(canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle);
  } catch (e) {
    debugPrint("⚠ Exact reminder failed ($e), falling back to inexact");
    await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
  }
}

/// Ставить (або перевстановлює) нагадування для запису.
/// Старе нагадування цього запису завжди скасовується спочатку.
/// Ніколи не кидає винятків — помилка нагадування не повинна ламати збереження.
Future<void> scheduleReminder(DiaryEntry entry) async {
  try {
    final id = reminderIdFor(entry.luminId);
    await notifications.cancel(id);

    if (entry.remindAt == null) return;

    final date = tz.TZDateTime.from(entry.remindAt!, tz.local);
    if (!date.isAfter(tz.TZDateTime.now(tz.local))) {
      debugPrint("⛔ Reminder time already passed.");
      return;
    }

    await _zoned(
      id,
      entry.title.isEmpty ? "🔔 Нагадування" : entry.title,
      entry.body.isEmpty ? "Відкрий Mitsuri Diary 💖" : entry.body,
      date,
      payload: entry.luminId,
    );

    debugPrint("📌 Reminder scheduled for $date");
  } catch (e) {
    debugPrint("❌ Failed to schedule reminder: $e");
  }
}

/// Скасовує нагадування запису.
Future<void> cancelReminder(String luminId) async {
  try {
    await notifications.cancel(reminderIdFor(luminId));
  } catch (e) {
    debugPrint("❌ Failed to cancel reminder: $e");
  }
}

/// Найближчий момент [hour]:[minute] у локальному часовому поясі (сьогодні або завтра).
tz.TZDateTime nextInstanceOf(int hour, int minute, tz.TZDateTime now) {
  var next = tz.TZDateTime(now.location, now.year, now.month, now.day, hour, minute);
  if (!next.isAfter(now)) {
    next = tz.TZDateTime(now.location, now.year, now.month, now.day + 1, hour, minute);
  }
  return next;
}

/// Щоденне нагадування «запиши день». Ніколи не кидає винятків.
Future<void> scheduleDailyReminder({
  required int hour,
  required int minute,
  required String title,
  required String body,
}) async {
  try {
    await notifications.cancel(dailyReminderId);
    final first = nextInstanceOf(hour, minute, tz.TZDateTime.now(tz.local));
    await _zoned(dailyReminderId, title, body, first, repeatDaily: true);
    debugPrint("📅 Daily reminder from $first");
  } catch (e) {
    debugPrint("❌ Failed to schedule daily reminder: $e");
  }
}

Future<void> cancelDailyReminder() async {
  try {
    await notifications.cancel(dailyReminderId);
  } catch (e) {
    debugPrint("❌ Failed to cancel daily reminder: $e");
  }
}

/// Ставить щоденне нагадування заново за збереженими налаштуваннями.
Future<void> _restoreDailyReminder() async {
  try {
    final text = SettingsMemory.dailyReminderText;
    if (!SettingsMemory.dailyReminderEnabled || text == null) return;
    final time = SettingsMemory.dailyReminderTime;
    await scheduleDailyReminder(
      hour: time.hour,
      minute: time.minute,
      title: text.title,
      body: text.body,
    );
  } catch (e) {
    debugPrint("⚠ Daily reminder restore skipped: $e");
  }
}

/// Скасовує всі нагадування й ставить заново ті, що ще в майбутньому
/// (після відновлення бекапу або очищення бази). Щоденне нагадування зберігається.
Future<void> rescheduleAll(Iterable<DiaryEntry> entries) async {
  try {
    await notifications.cancelAll();
  } catch (e) {
    debugPrint("❌ Failed to cancel reminders: $e");
  }
  for (final e in entries) {
    if (e.remindAt != null && !e.isDeleted) await scheduleReminder(e);
  }
  await _restoreDailyReminder();
}
