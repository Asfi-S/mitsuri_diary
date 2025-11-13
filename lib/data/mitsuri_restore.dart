// lib/data/mitsuri_restore.dart

import 'dart:convert';
import 'dart:io';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../data/mitsuri_cipher.dart';

class MitsuriRestore {
  /// Імпортує зашифрований .mitsu файл у базу Mitsuri Notes
  static Future<void> importBackup(File file, String password) async {
    // 1. Читаємо файл цілком
    final raw = await file.readAsString();

    // 2. Розкодовуємо JSON
    final decodedPacket = jsonDecode(raw);

    // 3. Розшифровуємо JSON через MitsuriCipher
    final decrypted = MitsuriCipher.decryptJson(
      decodedPacket,
      password,
    );

    if (decrypted['entries'] is! List) {
      throw Exception("Некоректний файл Mitsuri");
    }

    // 4. Перетворюємо у моделі DiaryEntry
    final List<DiaryEntry> items = (decrypted['entries'] as List)
        .map((e) => DiaryEntry.fromJson(e))
        .toList();

    // 5. Зберігаємо всі записи в Hive
    for (final entry in items) {
      await AsfinMemory.save(entry);
    }
  }
}
