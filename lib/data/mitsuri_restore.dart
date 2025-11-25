// lib/data/mitsuri_restore.dart

import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';


import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../services/celestium_chest.dart';

class MitsuriRestore {
  /// Вибір файлу через FilePicker — працює на всіх платформах
  static Future<Uint8List?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'mitsu'],
    );

    if (result == null) return null;

    final bytes = result.files.single.bytes;
    final path = result.files.single.path;

    if (bytes != null) return bytes; // Android/iOS/Web

    if (path != null) {
      return await File(path).readAsBytes(); // Windows/macOS/Linux
    }

    return null;
  }

  /// Імпорт даних прямо з байтів
  static Future<void> importBackupBytes(Uint8List bytes, String password) async {
    // 1 — розпаковуємо ZIP
    final archive = ZipDecoder().decodeBytes(bytes);

    // 2 — шукаємо backup.mitsu
    final mitsu = archive.files.firstWhere(
          (file) => file.name == "backup.mitsu",
      orElse: () => throw Exception("Файл backup.mitsu не знайдено!"),
    );

    final encrypted = mitsu.content as List<int>;

    // 3 — розшифровуємо
    final chest = CelestiumChest();
    final decryptedJson = await chest.decryptBackup(encrypted, password);

    final list = jsonDecode(decryptedJson) as List;

    // 4 — перед імпортом видаляємо старе
    await AsfinMemory.notesBox?.clear();

    // 5 — вставляємо записи
    for (final obj in list) {
      await AsfinMemory.save(DiaryEntry.fromJson(obj));
    }
  }
}
