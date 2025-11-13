// lib/data/mitsuri_backup.dart

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../data/mitsuri_cipher.dart';

class MitsuriBackup {
  static Future<File> createBackup(String password) async {
    final entries = AsfinMemory.getAll();

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'entries': entries.map((e) => e.toJson()).toList(),
    };

    final encryptedPacket =
    await MitsuriCipher.encryptJson(data, password);

    final dir = await getApplicationDocumentsDirectory();

    final file = File(
      "${dir.path}/mitsuri_backup_${DateTime.now().millisecondsSinceEpoch}.mitsu",
    );

    await file.writeAsString(jsonEncode(encryptedPacket));

    return file;
  }
}
