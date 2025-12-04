// lib/data/mitsuri_restore.dart

import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../services/celestium_chest.dart';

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

  /// Відновлення з байтів ZIP
  static Future<bool> importBackupBytes(Uint8List bytes, String password) async {
    try {
      // 1 — Розпаковуємо ZIP
      final archive = ZipDecoder().decodeBytes(bytes);

      // 2 — Дістаємо backup.mitsu
      final file = archive.files.firstWhere(
            (f) => f.name.endsWith(".mitsu"),
      );

      final encrypted = file.content as Uint8List;

      // 3 — Дешифруємо
      final chest = CelestiumChest();
      final jsonStr = await chest.decryptBackup(encrypted, password);

      // 4 — JSON → DiaryEntry
      final list = jsonDecode(jsonStr) as List;

      await AsfinMemory.notesBox?.clear();

      for (final item in list) {
        await AsfinMemory.save(DiaryEntry.fromJson(item));
      }

      print("✔ Restore completed");
      return true;
    } catch (e) {
      print("❌ Restore failed: $e");
      return false;
    }
  }
}
