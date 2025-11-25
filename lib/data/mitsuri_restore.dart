// lib/data/mitsuri_restore.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../services/celestium_chest.dart';

class MitsuriRestore {
  /// Відкриває діалог вибору бекапу й повертає сирі байти файлу.
  ///
  /// Повертає Uint8List або null, якщо користувач натиснув Cancel.
  static Future<Uint8List?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip', 'mitsu'],
      withData: true, // на Android/iOS отримаємо bytes прямо з плагіна
    );

    if (result == null || result.files.isEmpty) return null;

    final file = result.files.single;

    // 1) Якщо плагін вже дав байти — використовуємо їх
    if (file.bytes != null) {
      return file.bytes!;
    }

    // 2) Якщо є шлях до файлу — дочитуємо з нього (актуально для Windows/Linux/macOS)
    final path = file.path;
    if (path != null) {
      final f = File(path);
      return await f.readAsBytes();
    }

    return null;
  }

  /// Імпортує бекап із уже прочитаних байтів.
  ///
  /// [rawBytes] — або ZIP із файлом backup.mitsu, або одразу шифрований .mitsu.
  static Future<void> importBackupBytes(Uint8List rawBytes, String password) async {
    // 1 — пробуємо розпакувати як ZIP
    List<int> encrypted;
    try {
      final archive = ZipDecoder().decodeBytes(rawBytes);
      final mitsu = archive.files.firstWhere(
            (f) => f.name == 'backup.mitsu',
        orElse: () => throw Exception('Файл backup.mitsu не знайдено в архіві'),
      );
      encrypted = mitsu.content as List<int>;
    } catch (_) {
      // Якщо не схожий на ZIP — вважаємо, що це одразу .mitsu
      encrypted = rawBytes;
    }

    // 2 — дешифруємо
    final chest = CelestiumChest();
    final decryptedJson = await chest.decryptBackup(encrypted, password);

    // 3 — парсимо JSON
    final list = jsonDecode(decryptedJson) as List;

    // (опційно) чистимо існуючі нотатки перед імпортом
    await AsfinMemory.notesBox?.clear();

    for (final obj in list) {
      await AsfinMemory.save(DiaryEntry.fromJson(obj));
    }
  }
}
