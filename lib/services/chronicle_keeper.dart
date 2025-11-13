// lib/services/chronicle_keeper.dart
import 'package:hive/hive.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';

class ChronicleKeeper {
  /// Посилання на зашифровану Hive коробку
  final Box<DiaryEntry> box = AsfinMemory.notesBox!;

  /// Додати новий запис
  Future<void> addNote(DiaryEntry entry) async {
    await box.put(entry.luminId, entry);
  }

  /// Отримати запис за id
  DiaryEntry? getNote(String id) {
    return box.get(id);
  }

  /// Видалити запис
  Future<void> delete(String id) async {
    await box.delete(id);
  }

  /// Отримати всі записи
  List<DiaryEntry> getAll() {
    return box.values.toList();
  }
}
