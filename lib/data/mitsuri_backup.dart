// lib/data/mitsuri_backup.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';


import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import '../services/celestium_chest.dart';
import '../data/asfin_memory.dart';

class MitsuriBackup {
  /// Створює ZIP-бекуп (зашифрований).
  static Future<String?> createBackup(String password) async {
    // 1 — беремо записи
    final entries = AsfinMemory.getAll();
    final jsonStr = jsonEncode(entries.map((e) => e.toJson()).toList());

    // 2 — шифруємо
    final chest = CelestiumChest();
    final encryptedBytes = await chest.encryptBackup(jsonStr, password);

    // 3 — ZIP
    final archive = Archive()
      ..addFile(
        ArchiveFile(
          'backup.mitsu',
          encryptedBytes.length,
          encryptedBytes,
        ),
      );

    final zipped = ZipEncoder().encode(archive);
    if (zipped == null) throw Exception("Failed to zip backup");

    // 4 — вибір місця збереження
    final savePath = await FilePicker.platform.saveFile(
      dialogTitle: "Save Mitsuri Backup",
      fileName: "MitsuriDiaryBackup.zip",
      type: FileType.custom,
      allowedExtensions: const ['zip', 'mitsu'],
    );

    if (savePath == null) return null;

    // 5 — Windows/macOS/Linux + Android/iOS
    final file = File(savePath);
    await file.writeAsBytes(zipped, flush: true);

    return savePath;
  }

  /// (Не використовується, але лишив, якщо знадобиться)
  static Future<String?> saveBackupWithPicker(Uint8List bytes) async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: "Save Mitsuri Backup",
      fileName: "MitsuriDiaryBackup.zip",
    );

    if (path == null) return null;

    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);

    return path;
  }
}
