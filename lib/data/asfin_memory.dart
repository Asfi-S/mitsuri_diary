import 'package:hive/hive.dart';
import '../models/diary_entry.dart';

class AsfinMemory {
  static Box<DiaryEntry>? notesBox;

  static Future<void> initWithKey(List<int> key) async {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DiaryEntryAdapter());
    }

    notesBox ??= await Hive.openBox<DiaryEntry>(
      'mitsuri_notes',
      encryptionCipher: HiveAesCipher(key),
    );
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

  static List<DiaryEntry> getAll() {
    final list = notesBox!.values.toList();
    list.sort((a, b) => b.tunedAt.compareTo(a.tunedAt));
    return list;
  }

  static Future<void> clear() async {
    await notesBox?.clear();
  }
}
