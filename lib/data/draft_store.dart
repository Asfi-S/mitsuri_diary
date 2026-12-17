// lib/data/draft_store.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// Незбережений стан редактора. Ключ — luminId запису або [EntryDraft.newKey].
class EntryDraft {
  static const newKey = '__new__';

  final String title;
  final String body;
  final List<String> tags;
  final int mood;
  final bool isPinned;
  final DateTime? remindAt;
  final DateTime bornAt;
  final DateTime savedAt;

  const EntryDraft({
    required this.title,
    required this.body,
    required this.tags,
    required this.mood,
    required this.isPinned,
    required this.remindAt,
    required this.bornAt,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'tags': tags,
        'mood': mood,
        'isPinned': isPinned,
        'remindAt': remindAt?.toIso8601String(),
        'bornAt': bornAt.toIso8601String(),
        'savedAt': savedAt.toIso8601String(),
      };

  factory EntryDraft.fromJson(Map<String, dynamic> j) => EntryDraft(
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        tags: List<String>.from(j['tags'] as List? ?? const []),
        mood: j['mood'] as int? ?? 3,
        isPinned: j['isPinned'] as bool? ?? false,
        remindAt: j['remindAt'] != null ? DateTime.parse(j['remindAt'] as String) : null,
        bornAt: DateTime.parse(j['bornAt'] as String),
        savedAt: DateTime.parse(j['savedAt'] as String),
      );
}

/// Чернетки зберігаються в окремій базі, зашифрованій тим самим ключем, що й щоденник.
/// Помилки тут ніколи не ламають редактор — у гіршому разі чернетка просто не збережеться.
class DraftStore {
  static const _boxName = 'mitsuri_drafts';
  static Box<String>? _box;

  static Future<void> init(List<int> key, {bool keyIsNew = false}) async {
    if (_box != null) return;
    try {
      // Новий ключ — старі чернетки однаково не прочитати
      if (keyIsNew) await Hive.deleteBoxFromDisk(_boxName);
      _box = await Hive.openBox<String>(_boxName, encryptionCipher: HiveAesCipher(key));
    } catch (e) {
      debugPrint("⚠ Drafts box broken ($e), recreating");
      try {
        await Hive.deleteBoxFromDisk(_boxName);
        _box = await Hive.openBox<String>(_boxName, encryptionCipher: HiveAesCipher(key));
      } catch (e) {
        debugPrint("❌ Drafts unavailable: $e");
      }
    }
  }

  static EntryDraft? load(String key) {
    try {
      final raw = _box?.get(key);
      if (raw == null) return null;
      return EntryDraft.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint("⚠ Draft '$key' unreadable: $e");
      return null;
    }
  }

  static Future<void> save(String key, EntryDraft draft) async {
    try {
      await _box?.put(key, jsonEncode(draft.toJson()));
    } catch (e) {
      debugPrint("⚠ Draft save failed: $e");
    }
  }

  static Future<void> delete(String key) async {
    try {
      await _box?.delete(key);
    } catch (e) {
      debugPrint("⚠ Draft delete failed: $e");
    }
  }

  /// Для «Очистити все» і відновлення бекапу.
  static Future<void> clear() async {
    try {
      await _box?.clear();
    } catch (e) {
      debugPrint("⚠ Drafts clear failed: $e");
    }
  }
}
