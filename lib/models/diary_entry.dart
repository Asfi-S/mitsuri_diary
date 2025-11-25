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

  DiaryEntry({
    required this.luminId,
    required this.chronicleText,
    required this.bornAt,
    required this.tunedAt,
  });

  /// 🔮 Розділяємо текст на заголовок + тіло
  String get title {
    final parts = chronicleText.split('\n');
    return parts.isNotEmpty && parts.first.trim().isNotEmpty
        ? parts.first.trim()
        : "Без назви";
  }

  String get body {
    final parts = chronicleText.split('\n');
    if (parts.length <= 1) return "";
    return parts.sublist(1).join("\n").trim();
  }

  /// 🕒 Локалізований формат дат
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

  /// 📝 Оновлення
  DiaryEntry copyWith({
    String? chronicleText,
    DateTime? tunedAt,
  }) {
    return DiaryEntry(
      luminId: luminId,
      chronicleText: chronicleText ?? this.chronicleText,
      bornAt: bornAt,
      tunedAt: tunedAt ?? DateTime.now(),
    );
  }

  /// 🌐 JSON для бекапів
  Map<String, dynamic> toJson() => {
    'luminId': luminId,
    'chronicleText': chronicleText,
    'bornAt': bornAt.toIso8601String(),
    'tunedAt': tunedAt.toIso8601String(),
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      luminId: json['luminId'],
      chronicleText: json['chronicleText'],
      bornAt: DateTime.parse(json['bornAt']),
      tunedAt: DateTime.parse(json['tunedAt']),
    );
  }
}
