import 'package:flutter_test/flutter_test.dart';
import 'package:mitsuri_diary/services/tag_store.dart';

void main() {
  group('normalizeTag', () {
    test('trims, strips #, collapses spaces', () {
      expect(normalizeTag('  ##Мрії   і  плани '), 'Мрії і плани');
    });
    test('empty → null', () {
      expect(normalizeTag('   '), isNull);
      expect(normalizeTag('###'), isNull);
    });
    test('limits length', () {
      expect(normalizeTag('a' * 50)!.length, TagStore.maxLength);
    });
  });

  test('findTag is case-insensitive and returns stored spelling', () {
    expect(findTag(['Work', 'life'], 'work'), 'Work');
    expect(findTag(['Work'], 'study'), isNull);
  });

  test('mergeTags keeps order and removes case duplicates', () {
    expect(mergeTags(['life', 'Work'], ['work', 'travel', 'life']),
        ['life', 'Work', 'travel']);
  });

  test('renameTagIn replaces and dedupes', () {
    expect(renameTagIn(['a', 'b', 'c'], 'b', 'z'), ['a', 'z', 'c']);
    expect(renameTagIn(['a', 'b'], 'b', 'a'), ['a']); // злиття
    expect(renameTagIn(['a'], 'x', 'y'), ['a']);
  });
}
