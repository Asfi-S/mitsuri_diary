// lib/services/trash_service.dart

import 'package:flutter/foundation.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import 'notification_service.dart';

/// Кошик: видалені записи зберігаються [keepFor] і лише потім зникають назавжди.
class TrashService {
  static const keepFor = Duration(days: 30);

  /// Переміщує запис у кошик і вимикає його нагадування.
  static Future<DiaryEntry> trash(DiaryEntry entry, {DateTime? now}) async {
    final trashed = entry.copyWith(deletedAt: now ?? DateTime.now());
    await AsfinMemory.save(trashed);
    await cancelReminder(entry.luminId);
    return trashed;
  }

  /// Повертає запис із кошика; майбутнє нагадування ставиться знову.
  static Future<void> restore(DiaryEntry entry) async {
    final restored = entry.copyWith(restore: true);
    await AsfinMemory.save(restored);
    await scheduleReminder(restored);
  }

  static Future<void> deleteForever(DiaryEntry entry) async {
    await AsfinMemory.delete(entry.luminId);
    await cancelReminder(entry.luminId);
  }

  static Future<void> empty() async {
    final ids = AsfinMemory.getTrash().map((e) => e.luminId).toList();
    await AsfinMemory.notesBox!.deleteAll(ids);
  }

  /// Видаляє записи, що пролежали в кошику довше [keepFor]. Викликається при старті.
  static Future<int> purgeExpired({DateTime? now}) async {
    final box = AsfinMemory.notesBox;
    if (box == null) return 0;
    final t = now ?? DateTime.now();
    final expired = [
      for (final e in box.values)
        if (isTrashExpired(e, t)) e.luminId,
    ];
    if (expired.isNotEmpty) {
      await box.deleteAll(expired);
      debugPrint("🗑 Purged ${expired.length} entries from trash");
    }
    return expired.length;
  }
}

bool isTrashExpired(DiaryEntry e, DateTime now) =>
    e.deletedAt != null && now.difference(e.deletedAt!) >= TrashService.keepFor;

/// Скільки повних днів запис ще пролежить у кошику (мінімум 0).
int trashDaysLeft(DiaryEntry e, DateTime now) {
  if (e.deletedAt == null) return TrashService.keepFor.inDays;
  final left = TrashService.keepFor - now.difference(e.deletedAt!);
  return left.isNegative ? 0 : (left.inHours / 24).ceil();
}
