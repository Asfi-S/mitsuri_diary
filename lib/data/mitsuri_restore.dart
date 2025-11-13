import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import '../data/asfin_memory.dart';
import '../services/celestium_chest.dart';
import '../models/diary_entry.dart';

class MitsuriRestore {
  static Future<void> importBackup(File file, String password) async {
    final bytes = file.readAsBytesSync();

    // ZIP → архів
    final archive = ZipDecoder().decodeBytes(bytes);
    final mitsu = archive.files.firstWhere(
          (e) => e.name == "backup.mitsu",
      orElse: () => throw Exception("Файл backup.mitsu не знайдено!"),
    );

    // decrypt
    final chest = CelestiumChest();
    final decrypted = await chest.decryptBackup(
      mitsu.content as List<int>,
      password,
    );

    final list = jsonDecode(decrypted) as List;

    for (final item in list) {
      await AsfinMemory.save(DiaryEntry.fromJson(item));
    }
  }
}
