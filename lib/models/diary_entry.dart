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

  // 🆕 Настрій (0-5)
  // 0=😢 1=🙁 2=😐 3=🙂 4=😊 5=🤩
  @HiveField(5)
  final int mood;

  DiaryEntry({
    required this.luminId,
    required this.chronicleText,
    required this.bornAt,
    required this.tunedAt,
    this.tags = const [],
    this.mood = 3, // середній mood за замовчуванням
  });

  /// Заголовок
  String get title {
    final parts = chronicleText.split('\n');
    return parts.isNotEmpty && parts.first.trim().isNotEmpty
        ? parts.first.trim()
        : "Без назви";
  }

  /// Текст (без першого рядка)
  String get body {
    final parts = chronicleText.split('\n');
    if (parts.length <= 1) return "";
    return parts.sublist(1).join("\n").trim();
  }

  /// Локалізовані дати
  String bornAtFormatted(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final date = DateFormat.yMMMd(locale).format(bornAt);
    final time = DateFormat.Hm(locale).format(bornAt);
    return "$date · $time";
  }

  String tunedAtFormatted(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final date = DateFormat.yMMMd(locale).format(tunedAt);
    final time = DateFormat.Hm(locale).format(tunedAt);
    return "$date · $time";
  }

  /// 🔄 copyWith оновлено під mood + tags
  DiaryEntry copyWith({
    String? chronicleText,
    DateTime? tunedAt,
    List<String>? tags,
    int? mood,
  }) {
    return DiaryEntry(
      luminId: luminId,
      chronicleText: chronicleText ?? this.chronicleText,
      bornAt: bornAt,
      tunedAt: tunedAt ?? DateTime.now(),
      tags: tags ?? this.tags,
      mood: mood ?? this.mood,
    );
  }

  /// JSON -> бекапи
  Map<String, dynamic> toJson() => {
    'luminId': luminId,
    'chronicleText': chronicleText,
    'bornAt': bornAt.toIso8601String(),
    'tunedAt': tunedAt.toIso8601String(),
    'tags': tags,
    'mood': mood,
  };

  /// JSON імпорт
  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      luminId: json['luminId'],
      chronicleText: json['chronicleText'],
      bornAt: DateTime.parse(json['bornAt']),
      tunedAt: DateTime.parse(json['tunedAt']),
      tags: List<String>.from(json['tags'] ?? []),
      mood: json['mood'] ?? 3,
    );
  }
}
