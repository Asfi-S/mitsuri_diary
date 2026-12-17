// lib/services/mood_analytics.dart
//
// Чисті обчислення для екрана статистики настрою (без Flutter-віджетів).

import '../models/diary_entry.dart';

enum StatsPeriod { week, month, year, all }

extension StatsPeriodDays on StatsPeriod {
  /// null — за весь час.
  int? get days => switch (this) {
        StatsPeriod.week => 7,
        StatsPeriod.month => 30,
        StatsPeriod.year => 365,
        StatsPeriod.all => null,
      };

  /// Тиждень і місяць — точки по днях; рік і весь час — по місяцях.
  bool get byMonth => this == StatsPeriod.year || this == StatsPeriod.all;
}

/// Одна точка графіка: початок дня або місяця і середній настрій (null — записів не було).
class MoodPoint {
  final DateTime start;
  final double? average;
  final int count;
  const MoodPoint(this.start, this.average, this.count);
}

class TagMood {
  final String tag;
  final double average;
  final int count;
  const TagMood(this.tag, this.average, this.count);
}

class MoodStatsData {
  final int total;
  final double? average;
  final List<int> distribution; // 6 значень, індекс = настрій 0–5
  final List<MoodPoint> trend;
  final List<TagMood> byTag;
  final int streak; // днів поспіль із записами, до сьогодні включно

  const MoodStatsData({
    required this.total,
    required this.average,
    required this.distribution,
    required this.trend,
    required this.byTag,
    required this.streak,
  });
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

MoodStatsData computeMoodStats(
  Iterable<DiaryEntry> all,
  StatsPeriod period, {
  DateTime? now,
}) {
  final today = _day(now ?? DateTime.now());
  final days = period.days;
  // DateTime(y, m, d - n), а не subtract(Duration) — інакше перехід на літній час зсуває день
  final from = days == null ? null : DateTime(today.year, today.month, today.day - (days - 1));

  final entries = [
    for (final e in all)
      if (from == null || !_day(e.bornAt).isBefore(from)) e,
  ];

  // Розподіл і середнє
  final distribution = List.filled(moodEmojis.length, 0);
  var sum = 0;
  for (final e in entries) {
    final m = e.mood.clamp(0, moodEmojis.length - 1);
    distribution[m]++;
    sum += m;
  }
  final average = entries.isEmpty ? null : sum / entries.length;

  // Тренд
  final trend = <MoodPoint>[];
  if (period.byMonth) {
    DateTime first;
    if (from != null) {
      first = DateTime(from.year, from.month);
    } else if (entries.isNotEmpty) {
      final earliest = entries.map((e) => e.bornAt).reduce((a, b) => a.isBefore(b) ? a : b);
      first = DateTime(earliest.year, earliest.month);
    } else {
      first = DateTime(today.year, today.month);
    }
    final buckets = <DateTime, List<int>>{};
    for (final e in entries) {
      (buckets[DateTime(e.bornAt.year, e.bornAt.month)] ??= []).add(e.mood);
    }
    for (var m = first;
        !m.isAfter(today);
        m = DateTime(m.year, m.month + 1)) {
      trend.add(_point(m, buckets[m]));
    }
  } else {
    final buckets = <DateTime, List<int>>{};
    for (final e in entries) {
      (buckets[_day(e.bornAt)] ??= []).add(e.mood);
    }
    for (var d = from!; !d.isAfter(today); d = DateTime(d.year, d.month, d.day + 1)) {
      trend.add(_point(d, buckets[d]));
    }
  }

  // По тегах
  final tagMoods = <String, List<int>>{};
  for (final e in entries) {
    for (final tag in e.tags) {
      (tagMoods[tag] ??= []).add(e.mood);
    }
  }
  final byTag = [
    for (final entry in tagMoods.entries)
      TagMood(entry.key, _avg(entry.value)!, entry.value.length),
  ]..sort((a, b) => b.count != a.count
      ? b.count.compareTo(a.count)
      : b.average.compareTo(a.average));

  return MoodStatsData(
    total: entries.length,
    average: average,
    distribution: distribution,
    trend: trend,
    byTag: byTag,
    streak: writingStreak(all.map((e) => e.bornAt), today),
  );
}

MoodPoint _point(DateTime start, List<int>? moods) =>
    MoodPoint(start, _avg(moods), moods?.length ?? 0);

double? _avg(List<int>? v) =>
    (v == null || v.isEmpty) ? null : v.reduce((a, b) => a + b) / v.length;

/// Скільки днів поспіль є записи. Якщо сьогодні ще не писали, серія рахується
/// від учора (щоб вона не «згоряла» зранку).
int writingStreak(Iterable<DateTime> dates, DateTime today) {
  final days = {for (final d in dates) _day(d)};
  var cursor = _day(today);
  if (!days.contains(cursor)) cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}
