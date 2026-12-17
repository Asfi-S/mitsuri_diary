import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/diary_entry.dart';

class AsfinMemory {
  static const _boxName = 'mitsuri_notes';

  static Box<DiaryEntry>? notesBox;

  /// true, якщо стару базу не вдалося відкрити і її відкладено вбік
  /// (файл `mitsuri_notes.broken-*.hive` лишається на диску).
  static bool recoveredFromCorruption = false;

  /// Відкриває зашифровану базу.
  ///
  /// [keyIsNew] — ключ щойно згенеровано. Якщо при цьому файл бази вже існує,
  /// старий ключ втрачено: Hive з новим ключем мовчки «відремонтував» би
  /// (обрізав) файл, тому спершу відкладаємо його, щоб дані не зникли.
  static Future<void> initWithKey(List<int> key, {bool keyIsNew = false}) async {
    if (notesBox != null) return;

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DiaryEntryAdapter());
    }

    if (keyIsNew && await _quarantineIfExists()) {
      recoveredFromCorruption = true;
    }

    try {
      notesBox = await _open(key);
    } catch (e) {
      debugPrint("❌ Failed to open diary box: $e");
      await _quarantineIfExists();
      recoveredFromCorruption = true;
      notesBox = await _open(key);
    }
  }

  static Future<Box<DiaryEntry>> _open(List<int> key) => Hive.openBox<DiaryEntry>(
        _boxName,
        encryptionCipher: HiveAesCipher(key),
      );

  /// Перейменовує файл бази на `*.broken-<timestamp>.hive`. true — якщо був файл.
  static Future<bool> _quarantineIfExists() async {
    if (kIsWeb) return false;
    // Hive.initFlutter() без subDir зберігає бази в Documents
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_boxName.hive');
    if (!await file.exists() || await file.length() == 0) return false;

    final ts = DateTime.now().millisecondsSinceEpoch;
    await file.rename('${dir.path}/$_boxName.broken-$ts.hive');
    final lock = File('${dir.path}/$_boxName.lock');
    if (await lock.exists()) await lock.delete();
    debugPrint("⚠ Diary box quarantined as $_boxName.broken-$ts.hive");
    return true;
  }

  static Future<void> save(DiaryEntry entry) async {
    await notesBox!.put(entry.luminId, entry);
  }

  static Future<void> delete(String id) async {
    await notesBox!.delete(id);
  }

  static DiaryEntry? get(String id) {
    return notesBox!.get(id);
  }

  /// Лише активні записи (без кошика).
  static Iterable<DiaryEntry> live(Iterable<DiaryEntry> values) =>
      values.where((e) => !e.isDeleted);

  /// Активні записи, новіші зміни першими.
  static List<DiaryEntry> getAll() {
    final list = live(notesBox!.values).toList();
    list.sort((a, b) => b.tunedAt.compareTo(a.tunedAt));
    return list;
  }

  /// Записи в кошику, нещодавно видалені першими.
  static List<DiaryEntry> getTrash() {
    final list = notesBox!.values.where((e) => e.isDeleted).toList();
    list.sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
    return list;
  }

  static Future<void> clear() async {
    await notesBox?.clear();
  }
}
