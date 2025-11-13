// lib/data/asfin_memory.dart

import 'package:hive/hive.dart';
import '../models/diary_entry.dart';

class AsfinMemory {
  static Box<DiaryEntry>? notesBox;

  /// Ініціалізація з AES-ключем
  static Future<void> initWithKey(List<int> key) async {
    notesBox = await Hive.openBox<DiaryEntry>(
      'mitsuri_notes',
      encryptionCipher: HiveAesCipher(key),
    );
  }

  /// Зберегти запис
  static Future<void> save(DiaryEntry entry) async {
    await notesBox!.put(entry.luminId, entry);
  }

  /// Видалити запис
  static Future<void> delete(String id) async {
    await notesBox!.delete(id);
  }

  /// Отримати запис
  static DiaryEntry? get(String id) {
    return notesBox!.get(id);
  }

  /// Отримати всі записи
  static List<DiaryEntry> getAll() {
    return notesBox!.values.toList();
  }
}
