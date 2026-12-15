// lib/data/mitsuri_restore.dart

import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../services/celestium_chest.dart';
import '../services/notification_service.dart';

class MitsuriRestore {
  /// Вибір файлу через FilePicker (Android/iOS/Web/PC)
  static Future<Uint8List?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'mitsu'],
      withData: true,            // 🔥 критично важливо
    );

    if (result == null) return null;

    return result.files.single.bytes; // результат гарантовано у байтах
  }

  /// Відновлення з байтів ZIP. Повертає кількість відновлених записів.
  ///
  /// Кидає [RestoreException] при будь-якій помилці. Поточні записи
  /// замінюються лише після того, як увесь бекап успішно розшифровано
  /// й розібрано — тож невдале відновлення нічого не стирає.
  static Future<int> importBackupBytes(Uint8List bytes, String password) async {
    // 1 — Розпаковуємо ZIP і дістаємо backup.mitsu
    final List<int> encrypted;
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final file = archive.files.firstWhere((f) => f.name.endsWith(".mitsu"));
      encrypted = file.content as List<int>;
      // salt(16) + nonce(12) + mac(16) — менше не може бути
      if (encrypted.length < 44) throw const FormatException("backup too short");
    } catch (e) {
      throw RestoreException(RestoreError.badFile, e);
    }

    // 2 — Дешифруємо (AES-GCM: невірний пароль = помилка автентифікації)
    final String jsonStr;
    try {
      jsonStr = await CelestiumChest().decryptBackup(encrypted, password);
    } catch (e) {
      throw RestoreException(RestoreError.wrongPassword, e);
    }

    // 3 — JSON → DiaryEntry (усе розбираємо ДО очищення бази)
    final Map<String, DiaryEntry> entries;
    try {
      final list = jsonDecode(jsonStr) as List;
      entries = {
        for (final item in list)
          (item as Map<String, dynamic>)['luminId'] as String:
              DiaryEntry.fromJson(item),
      };
    } catch (e) {
      throw RestoreException(RestoreError.badFile, e);
    }

    // 4 — Замінюємо записи
    final box = AsfinMemory.notesBox!;
    await box.clear();
    await box.putAll(entries);

    // 5 — Нагадування: старі скасовуємо, майбутні з бекапу ставимо
    await rescheduleAll(entries.values);

    debugPrint("✔ Restore completed: ${entries.length} entries");
    return entries.length;
  }
}

enum RestoreError { badFile, wrongPassword }

class RestoreException implements Exception {
  final RestoreError error;
  final Object? cause;

  RestoreException(this.error, [this.cause]);

  @override
  String toString() => "RestoreException($error): $cause";
}
