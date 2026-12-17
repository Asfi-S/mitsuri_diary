import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

part 'diary_entry.g.dart';

const moodEmojis = ['😢', '🙁', '😐', '🙂', '😊', '🤩'];

/// Емодзі настрою 0–5 (значення поза межами обрізаються, а не кидають RangeError).
String moodEmoji(int mood) => moodEmojis[mood.clamp(0, moodEmojis.length - 1)];

@HiveType(typeId: 1)
class DiaryEntry extends HiveObject {
  @HiveField(0)
  final String luminId;

  @HiveField(1)
  final String chronicleText;

  @HiveField(2)
  final DateTime bornAt;

  @HiveField(3)
  final DateTime tunedAt;

  // 🏷 Теги
  @HiveField(4)
  final List<String> tags;

  // 😃 Mood 0-5
  @HiveField(5)
  final int mood;

  // 📌 Закріплений запис
  @HiveField(6)
  final bool isPinned;

  // 🔔 Нагадування (null якщо не встановлено)
  @HiveField(7)
  final DateTime? remindAt;

  // 🗑 Коли запис перемістили в кошик (null — запис активний)
  @HiveField(8)
  final DateTime? deletedAt;

  DiaryEntry({
    required this.luminId,
    required this.chronicleText,
    required this.bornAt,
    required this.tunedAt,
    this.tags = const [],
    this.mood = 3,
    this.isPinned = false,
    this.remindAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  /// Заголовок
  String get title {
    final parts = chronicleText.split('\n');
    return parts.isNotEmpty && parts.first.trim().isNotEmpty
        ? parts.first.trim()
        : "Без назви";
  }

  /// Текст
  String get body {
    final parts = chronicleText.split('\n');
    if (parts.length <= 1) return "";
    return parts.sublist(1).join("\n").trim();
  }

  String bornAtFormatted(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return "${DateFormat.yMMMd(locale).format(bornAt)} · ${DateFormat.Hm(locale).format(bornAt)}";
  }

  String tunedAtFormatted(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return "${DateFormat.yMMMd(locale).format(tunedAt)} · ${DateFormat.Hm(locale).format(tunedAt)}";
  }

  /// 🟣 Форматування нагадування (без помилок якщо null)
  String remindAtFormatted(BuildContext context) {
    if (remindAt == null) return "—";
    final locale = Localizations.localeOf(context).languageCode;
    return "${DateFormat.yMMMd(locale).format(remindAt!)} · ${DateFormat.Hm(locale).format(remindAt!)}";
  }

  /// ✨ copyWith з підтримкою remindAt
  ///
  /// [tunedAt] не змінюється, якщо не передано явно (закріплення ≠ редагування).
  /// [clearRemind] = true прибирає нагадування (бо `remindAt: null` означає «не змінювати»).
  /// [restore] = true виймає запис із кошика.
  DiaryEntry copyWith({
    String? chronicleText,
    DateTime? bornAt,
    DateTime? tunedAt,
    List<String>? tags,
    int? mood,
    bool? isPinned,
    DateTime? remindAt,
    bool clearRemind = false,
    DateTime? deletedAt,
    bool restore = false,
  }) {
    return DiaryEntry(
      luminId: luminId,
      chronicleText: chronicleText ?? this.chronicleText,
      bornAt: bornAt ?? this.bornAt,
      tunedAt: tunedAt ?? this.tunedAt,
      tags: tags ?? this.tags,
      mood: mood ?? this.mood,
      isPinned: isPinned ?? this.isPinned,
      remindAt: clearRemind ? null : (remindAt ?? this.remindAt),
      deletedAt: restore ? null : (deletedAt ?? this.deletedAt),
    );
  }

  // ================== JSON ==================

  Map<String, dynamic> toJson() => {
    'luminId': luminId,
    'chronicleText': chronicleText,
    'bornAt': bornAt.toIso8601String(),
    'tunedAt': tunedAt.toIso8601String(),
    'tags': tags,
    'mood': mood,
    'isPinned': isPinned,
    'remindAt': remindAt?.toIso8601String(),
    if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      luminId: json['luminId'],
      chronicleText: json['chronicleText'],
      bornAt: DateTime.parse(json['bornAt']),
      tunedAt: DateTime.parse(json['tunedAt']),
      tags: List<String>.from(json['tags'] ?? []),
      mood: json['mood'] ?? 3,
      isPinned: json['isPinned'] ?? false,
      remindAt: json['remindAt'] != null ? DateTime.parse(json['remindAt']) : null,
      deletedAt: json['deletedAt'] != null ? DateTime.parse(json['deletedAt']) : null,
    );
  }
}
