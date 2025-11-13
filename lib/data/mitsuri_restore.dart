// lib/data/mitsuri_restore.dart

import 'dart:convert';
import 'dart:io';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../data/mitsuri_cipher.dart';

class MitsuriRestore {
  static Future<void> importBackup(File file, String password) async {
    final raw = await file.readAsString();
    final packet = jsonDecode(raw);

    final decrypted =
    await MitsuriCipher.decryptJson(packet, password);

    if (decrypted['entries'] is! List) {
      throw Exception("Файл пошкоджено або не є Mitsuri Backup");
    }

    final items = (decrypted['entries'] as List)
        .map((e) => DiaryEntry.fromJson(e))
        .toList();

    for (final entry in items) {
      await AsfinMemory.save(entry);
    }
  }
}
