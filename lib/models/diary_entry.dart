import 'package:hive/hive.dart';

part 'diary_entry.g.dart';

@HiveType(typeId: 1)
class DiaryEntry {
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

  DiaryEntry copyWith({
    String? chronicleText,
    DateTime? tunedAt,
  }) {
    return DiaryEntry(
      luminId: luminId,
      chronicleText: chronicleText ?? this.chronicleText,
      bornAt: bornAt,
      tunedAt: tunedAt ?? this.tunedAt,
    );
  }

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
