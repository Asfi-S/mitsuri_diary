// lib/data/mitsuri_backup.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';

import '../services/celestium_chest.dart';
import '../data/asfin_memory.dart';

class MitsuriBackup {
  /// Створює ZIP-бекап (всередині backup.mitsu з зашифрованими даними).
  static Future<String?> createBackup(
    String password, {
    String dialogTitle = "Save Mitsuri Diary backup",
  }) async {
    // 1 — беремо всі записи з пам’яті (разом із кошиком — він теж відновлюється)
    final entries = AsfinMemory.notesBox!.values;
    final jsonStr = jsonEncode(entries.map((e) => e.toJson()).toList());

    // 2 — шифруємо JSON
    final chest = CelestiumChest();
    final encryptedBytes = await chest.encryptBackup(jsonStr, password);

    // 3 — пакуємо в ZIP як backup.mitsu
    final archive = Archive()
      ..addFile(
        ArchiveFile(
          'backup.mitsu',
          encryptedBytes.length,
          encryptedBytes,
        ),
      );

    final zipped = ZipEncoder().encode(archive);
    if (zipped == null) {
      throw Exception("Failed to zip backup");
    }

    final Uint8List fileBytes = Uint8List.fromList(zipped);

    // 4 — FilePicker сам ЗБЕРІГАЄ файл (на Android/iOS обов'язково передаємо bytes!)
    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: "MitsuriDiaryBackup_${_today()}.zip",
      type: FileType.custom,
      allowedExtensions: ['zip', 'mitsu'],
      bytes: fileBytes, // 🔑 ОСНОВНЕ: без цього Android кидає твою помилку
    );

    // Якщо юзер натиснув "Скасувати"
    if (savePath == null) return null;

    // На десктопі saveFile повертає шлях уже збереженого файлу,
    // на мобілці — URI/шлях, але файл вже точно записаний.
    return savePath;
  }

  static String _today() {
    final d = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return "${d.year}-${two(d.month)}-${two(d.day)}";
  }
}
