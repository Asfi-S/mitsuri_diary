// lib/data/mitsuri_backup.dart

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../data/asfin_memory.dart';
import '../data/mitsuri_cipher.dart';
import '../models/diary_entry.dart';

class MitsuriBackup {
  /// Створює зашифрований .mitsu файл із усіма нотатками
  static Future<File> createBackup(String password) async {
    // 1. Беремо всі записи
    final List<DiaryEntry> entries = AsfinMemory.getAll();

    // 2. Конвертуємо в JSON-сумісні мапи
    final jsonList = entries.map((e) => e.toJson()).toList();

    // 3. Шифруємо map через MitsuriCipher
    final encryptedPacket = MitsuriCipher.encryptJson(
      {'entries': jsonList},
      password,
    );

    // 4. Дістаємо Documents директорію
    final dir = await getApplicationDocumentsDirectory();

    final file = File('${dir.path}/mitsuri_backup.mitsu');

    // 5. Записуємо у файл
    await file.writeAsString(jsonEncode(encryptedPacket));

    return file;
  }
}
