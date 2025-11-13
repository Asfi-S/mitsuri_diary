// lib/data/mitsuri_backup.dart
import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import '../services/celestium_chest.dart';
import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';

class MitsuriBackup {
  static Future<File> createBackup(String password) async {
    // 1 — експортуємо всі записи
    final entries = AsfinMemory.getAll();
    final json = jsonEncode(entries.map((e) => e.toJson()).toList());

    // 2 — шифруємо
    final chest = CelestiumChest();
    final encrypted = await chest.encryptBackup(json, password);

    // 3 — упаковуємо ZIP
    final encoder = ZipEncoder();
    final archive = Archive()
      ..addFile(ArchiveFile(
        "backup.mitsu",
        encrypted.length,
        encrypted,
      ));

    final zipped = encoder.encode(archive)!;

    // 4 — вибір місця збереження
    final dir = Directory("/storage/emulated/0/Download");
    if (!dir.existsSync()) {
      throw "Не знайдено папку Downloads";
    }

    final file = File("${dir.path}/MitsuriDiary.zip");
    return file.writeAsBytes(zipped, flush: true);
  }
}
