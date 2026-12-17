import 'package:flutter_test/flutter_test.dart';
import 'package:mitsuri_diary/models/diary_entry.dart';
import 'package:mitsuri_diary/services/mood_analytics.dart';

DiaryEntry _e(DateTime born, int mood, [List<String> tags = const []]) => DiaryEntry(
      luminId: '${born.millisecondsSinceEpoch}$mood${tags.join()}',
      chronicleText: 'x',
      bornAt: born,
      tunedAt: born,
      mood: mood,
      tags: tags,
    );

void main() {
  final now = DateTime(2026, 12, 17, 20);

  test('week period keeps only last 7 days and builds 7 daily points', () {
    final data = computeMoodStats([
      _e(DateTime(2026, 12, 17, 9), 5),
      _e(DateTime(2026, 12, 11, 9), 1), // 7-й день назад включно
      _e(DateTime(2026, 12, 10, 9), 0), // поза тижнем
    ], StatsPeriod.week, now: now);

    expect(data.total, 2);
    expect(data.average, 3);
    expect(data.trend.length, 7);
    expect(data.trend.first.start, DateTime(2026, 12, 11));
    expect(data.trend.first.average, 1);
    expect(data.trend.last.average, 5);
    expect(data.trend[3].average, isNull); // день без записів
  });

  test('distribution counts and clamps moods', () {
    final data = computeMoodStats([
      _e(now, 2), _e(now, 2), _e(now, 9),
    ], StatsPeriod.all, now: now);
    expect(data.distribution, [0, 0, 2, 0, 0, 1]);
  });

  test('daily average for several entries on the same day', () {
    final data = computeMoodStats([
      _e(DateTime(2026, 12, 17, 8), 1),
      _e(DateTime(2026, 12, 17, 22), 4),
    ], StatsPeriod.week, now: now);
    expect(data.trend.last.average, 2.5);
    expect(data.trend.last.count, 2);
  });

  test('year and all periods group by month', () {
    final data = computeMoodStats([
      _e(DateTime(2026, 10, 3), 4),
      _e(DateTime(2026, 10, 20), 2),
      _e(DateTime(2026, 12, 1), 5),
    ], StatsPeriod.all, now: now);
    expect(data.trend.map((p) => p.start).toList(),
        [DateTime(2026, 10), DateTime(2026, 11), DateTime(2026, 12)]);
    expect(data.trend[0].average, 3);
    expect(data.trend[1].average, isNull);
  });

  test('mood by tag sorted by count', () {
    final data = computeMoodStats([
      _e(now, 5, ['love']),
      _e(now, 1, ['work']),
      _e(now, 3, ['work', 'love']),
      _e(now, 2, ['work']),
    ], StatsPeriod.all, now: now);
    expect(data.byTag.first.tag, 'work');
    expect(data.byTag.first.count, 3);
    expect(data.byTag.first.average, 2);
    expect(data.byTag[1].tag, 'love');
    expect(data.byTag[1].average, 4);
  });

  test('empty data', () {
    final data = computeMoodStats(const [], StatsPeriod.month, now: now);
    expect(data.total, 0);
    expect(data.average, isNull);
    expect(data.trend.length, 30);
    expect(data.streak, 0);
  });

  group('writingStreak', () {
    test('counts consecutive days ending today', () {
      expect(writingStreak([
        DateTime(2026, 12, 17, 1), DateTime(2026, 12, 16), DateTime(2026, 12, 15),
        DateTime(2026, 12, 13),
      ], now), 3);
    });

    test('not broken yet if today has no entry', () {
      expect(writingStreak([DateTime(2026, 12, 16), DateTime(2026, 12, 15)], now), 2);
    });

    test('broken when yesterday is missing', () {
      expect(writingStreak([DateTime(2026, 12, 15)], now), 0);
    });

    test('crosses month and DST boundaries', () {
      expect(writingStreak([
        DateTime(2026, 3, 30), DateTime(2026, 3, 29), DateTime(2026, 3, 28),
      ], DateTime(2026, 3, 30, 12)), 3);
    });
  });
}
