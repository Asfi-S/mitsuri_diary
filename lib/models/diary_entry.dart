import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

part 'diary_entry.g.dart';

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

  // 🧠 Mood 0-5
  @HiveField(5)
  final int mood;

  // 📌 Закріплений запис
  @HiveField(6)
  final bool isPinned;

  DiaryEntry({
    required this.luminId,
    required this.chronicleText,
    required this.bornAt,
    required this.tunedAt,
    this.tags = const [],
    this.mood = 3,
    this.isPinned = false,
  });

  /// Заголовок
  String get title {
    final parts = chronicleText.split('\n');
    return parts.isNotEmpty && parts.first.trim().isNotEmpty
        ? parts.first.trim()
        : "Без назви";
  }

  /// Основний текст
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

  /// copyWith 🔥
  DiaryEntry copyWith({
    String? chronicleText,
    DateTime? tunedAt,
    List<String>? tags,
    int? mood,
    bool? isPinned,
  }) {
    return DiaryEntry(
      luminId: luminId,
      chronicleText: chronicleText ?? this.chronicleText,
      bornAt: bornAt,
      tunedAt: tunedAt ?? DateTime.now(),
      tags: tags ?? this.tags,
      mood: mood ?? this.mood,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
    'luminId': luminId,
    'chronicleText': chronicleText,
    'bornAt': bornAt.toIso8601String(),
    'tunedAt': tunedAt.toIso8601String(),
    'tags': tags,
    'mood': mood,
    'isPinned': isPinned,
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
    );
  }
}
