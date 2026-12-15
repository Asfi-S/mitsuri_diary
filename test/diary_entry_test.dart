import 'package:flutter_test/flutter_test.dart';
import 'package:mitsuri_diary/models/diary_entry.dart';

DiaryEntry _entry({DateTime? remindAt}) => DiaryEntry(
      luminId: '1700000000000',
      chronicleText: 'Title\nBody line 1\nBody line 2',
      bornAt: DateTime(2025, 1, 1, 10),
      tunedAt: DateTime(2025, 1, 2, 12),
      tags: const ['life', 'idea'],
      mood: 4,
      remindAt: remindAt,
    );

void main() {
  group('DiaryEntry.copyWith', () {
    test('keeps tunedAt when not passed (pinning is not an edit)', () {
      final e = _entry();
      final pinned = e.copyWith(isPinned: true);
      expect(pinned.isPinned, isTrue);
      expect(pinned.tunedAt, e.tunedAt);
    });

    test('updates tunedAt when passed explicitly', () {
      final now = DateTime(2026, 5, 5);
      expect(_entry().copyWith(tunedAt: now).tunedAt, now);
    });

    test('keeps reminder by default, clearRemind removes it', () {
      final e = _entry(remindAt: DateTime(2030, 1, 1));
      expect(e.copyWith(mood: 1).remindAt, DateTime(2030, 1, 1));
      expect(e.copyWith(clearRemind: true).remindAt, isNull);
    });

    test('keeps id and bornAt', () {
      final e = _entry();
      final c = e.copyWith(chronicleText: 'X');
      expect(c.luminId, e.luminId);
      expect(c.bornAt, e.bornAt);
    });
  });

  test('title/body split', () {
    final e = _entry();
    expect(e.title, 'Title');
    expect(e.body, 'Body line 1\nBody line 2');
  });

  test('JSON round trip keeps every field', () {
    final e = _entry(remindAt: DateTime(2030, 3, 4, 5, 6));
    final r = DiaryEntry.fromJson(e.toJson());
    expect(r.luminId, e.luminId);
    expect(r.chronicleText, e.chronicleText);
    expect(r.bornAt, e.bornAt);
    expect(r.tunedAt, e.tunedAt);
    expect(r.tags, e.tags);
    expect(r.mood, e.mood);
    expect(r.isPinned, e.isPinned);
    expect(r.remindAt, e.remindAt);
  });

  test('moodEmoji clamps out-of-range values', () {
    expect(moodEmoji(0), moodEmojis.first);
    expect(moodEmoji(5), moodEmojis.last);
    expect(moodEmoji(-3), moodEmojis.first);
    expect(moodEmoji(42), moodEmojis.last);
  });
}
