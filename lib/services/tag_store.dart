// lib/services/tag_store.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';

/// Список тегів, з яких обирають у редакторі.
///
/// Зберігається в захищеному сховищі (назви тегів теж можуть бути особистими).
/// Теги, які є в записах, але відсутні у списку (наприклад, після відновлення
/// бекапу з іншого пристрою), все одно показуються — див. [available].
class TagStore {
  static const defaults = [
    'life', 'study', 'work', 'idea', 'dream', 'love', 'personal', 'important',
  ];

  static const maxLength = 24;
  static const _key = 'mitsuri_tag_list';
  static const _secure = FlutterSecureStorage();

  /// Сповіщає екрани, коли список змінився.
  static final ValueNotifier<List<String>> tags = ValueNotifier(List.of(defaults));

  static Future<void> init() async {
    try {
      final raw = await _secure.read(key: _key);
      if (raw != null) {
        tags.value = List<String>.from(jsonDecode(raw) as List);
      }
    } catch (e) {
      debugPrint("⚠ Tag list load failed: $e");
    }
  }

  static Future<void> _save(List<String> list) async {
    tags.value = List.unmodifiable(list);
    await _secure.write(key: _key, value: jsonEncode(list));
  }

  /// Теги для вибору: збережений список + усі теги, що трапляються в записах.
  static List<String> available(Iterable<DiaryEntry> entries) =>
      mergeTags(tags.value, entries.expand((e) => e.tags));

  /// Додає тег. Повертає нормалізовану назву або null, якщо назва порожня.
  static Future<String?> add(String raw) async {
    final name = normalizeTag(raw);
    if (name == null) return null;
    final existing = findTag(tags.value, name);
    if (existing != null) return existing;
    await _save([...tags.value, name]);
    return name;
  }

  /// Перейменовує тег у списку й у всіх записах. Повертає кількість змінених записів.
  static Future<int> rename(String from, String rawTo) async {
    final to = normalizeTag(rawTo);
    if (to == null || to == from) return 0;

    final list = tags.value.contains(from)
        ? tags.value.map((t) => t == from ? to : t).toList()
        : [...tags.value, to];
    await _save(dedupeTags(list));
    return _rewriteEntries((t) => renameTagIn(t, from, to));
  }

  /// Видаляє тег зі списку й з усіх записів. Самі записи лишаються.
  static Future<int> delete(String tag) async {
    await _save(tags.value.where((t) => t != tag).toList());
    return _rewriteEntries((t) => t.where((x) => x != tag).toList());
  }

  static Future<int> _rewriteEntries(List<String> Function(List<String>) change) async {
    final box = AsfinMemory.notesBox;
    if (box == null) return 0;
    final updated = <String, DiaryEntry>{};
    for (final e in box.values) {
      final next = change(e.tags);
      if (!listEquals(next, e.tags)) {
        updated[e.luminId] = e.copyWith(tags: next);
      }
    }
    if (updated.isNotEmpty) await box.putAll(updated);
    return updated.length;
  }
}

// ---------------------------------------------------------------
// Чисті функції — легко тестувати
// ---------------------------------------------------------------

/// Прибирає пробіли по краях і «#» на початку; обрізає до [TagStore.maxLength].
/// null — якщо нічого не лишилось.
String? normalizeTag(String raw) {
  var s = raw.trim().replaceFirst(RegExp(r'^#+'), '').trim();
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  if (s.isEmpty) return null;
  if (s.length > TagStore.maxLength) s = s.substring(0, TagStore.maxLength).trim();
  return s;
}

/// Шукає тег без урахування регістру; повертає збережене написання.
String? findTag(Iterable<String> list, String name) {
  final lower = name.toLowerCase();
  for (final t in list) {
    if (t.toLowerCase() == lower) return t;
  }
  return null;
}

/// Прибирає дублікати (без урахування регістру), зберігаючи порядок.
List<String> dedupeTags(Iterable<String> list) {
  final seen = <String>{};
  return [for (final t in list) if (seen.add(t.toLowerCase())) t];
}

List<String> mergeTags(Iterable<String> base, Iterable<String> extra) =>
    dedupeTags([...base, ...extra]);

/// Перейменовує тег у списку тегів запису без дублікатів.
List<String> renameTagIn(List<String> tags, String from, String to) =>
    dedupeTags(tags.map((t) => t == from ? to : t));
