// lib/data/mitsuri_backup.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../services/celestium_chest.dart';

class MitsuriBackup {
  /// Створює зашифрований ZIP-бекап і дає користувачу обрати місце збереження.
  ///
  /// Повертає шлях до файлу (або null, якщо користувач натиснув Cancel).
  static Future<String?> createBackup(String password) async {
    // 1 — витягуємо всі записи
    final entries = AsfinMemory.getAll();
    final jsonStr = jsonEncode(
      entries.map((e) => e.toJson()).toList(),
    );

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
      throw Exception('Не вдалося створити ZIP-архів');
    }

    // 4 — FilePicker сам запише файл (і на Android/iOS, і на Windows)
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Mitsuri backup',
      fileName: 'MitsuriDiaryBackup.zip',
      bytes: Uint8List.fromList(zipped),
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );

    // На мобільних path може бути null, якщо користувач скасував
    return path;
  }
}
