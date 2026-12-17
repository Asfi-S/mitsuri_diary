import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mitsuri_diary/data/asfin_memory.dart';
import 'package:mitsuri_diary/data/draft_store.dart';
import 'package:mitsuri_diary/models/diary_entry.dart';
import 'package:mitsuri_diary/services/trash_service.dart';

DiaryEntry _entry(String id, {DateTime? deletedAt}) => DiaryEntry(
      luminId: id,
      chronicleText: 'Title $id\nBody',
      bornAt: DateTime(2026, 12, 1),
      tunedAt: DateTime(2026, 12, 1),
      deletedAt: deletedAt,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  final key = List<int>.generate(32, (i) => 255 - i);

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('mitsuri_trash_test');
    Hive.init(dir.path);
    await AsfinMemory.initWithKey(key);
    await DraftStore.init(key);
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  setUp(() async {
    await AsfinMemory.clear();
    await DraftStore.clear();
  });

  group('trash', () {
    test('trashed entries are hidden from getAll and listed in getTrash', () async {
      await AsfinMemory.save(_entry('a'));
      await AsfinMemory.save(_entry('b'));

      await TrashService.trash(AsfinMemory.get('a')!);

      expect(AsfinMemory.getAll().map((e) => e.luminId), ['b']);
      expect(AsfinMemory.getTrash().single.luminId, 'a');
      expect(AsfinMemory.get('a')!.isDeleted, isTrue);
    });

    test('restore brings the entry back', () async {
      await AsfinMemory.save(_entry('a'));
      await TrashService.trash(AsfinMemory.get('a')!);
      await TrashService.restore(AsfinMemory.get('a')!);

      expect(AsfinMemory.getAll().single.luminId, 'a');
      expect(AsfinMemory.getTrash(), isEmpty);
    });

    test('purge removes only entries older than 30 days', () async {
      final now = DateTime(2026, 12, 31);
      await AsfinMemory.save(_entry('old', deletedAt: now.subtract(const Duration(days: 31))));
      await AsfinMemory.save(_entry('fresh', deletedAt: now.subtract(const Duration(days: 3))));
      await AsfinMemory.save(_entry('live'));

      expect(await TrashService.purgeExpired(now: now), 1);
      expect(AsfinMemory.get('old'), isNull);
      expect(AsfinMemory.get('fresh'), isNotNull);
      expect(AsfinMemory.get('live'), isNotNull);
    });

    test('empty and deleteForever', () async {
      await AsfinMemory.save(_entry('a', deletedAt: DateTime(2026, 12, 1)));
      await AsfinMemory.save(_entry('b', deletedAt: DateTime(2026, 12, 2)));
      await AsfinMemory.save(_entry('c'));

      await TrashService.deleteForever(AsfinMemory.get('a')!);
      expect(AsfinMemory.get('a'), isNull);

      await TrashService.empty();
      expect(AsfinMemory.getTrash(), isEmpty);
      expect(AsfinMemory.getAll().single.luminId, 'c');
    });

    test('deletedAt survives Hive write/read (adapter field 8)', () async {
      final when = DateTime(2026, 12, 5, 10, 30);
      await AsfinMemory.save(_entry('a', deletedAt: when));
      await AsfinMemory.notesBox!.close();
      AsfinMemory.notesBox = null;
      await AsfinMemory.initWithKey(key);
      expect(AsfinMemory.get('a')!.deletedAt, when);
    });

    test('days left', () {
      final e = _entry('a', deletedAt: DateTime(2026, 12, 1, 12));
      expect(trashDaysLeft(e, DateTime(2026, 12, 1, 13)), 30);
      expect(trashDaysLeft(e, DateTime(2026, 12, 30, 12)), 1);
      expect(trashDaysLeft(e, DateTime(2027, 2, 1)), 0);
      expect(isTrashExpired(e, DateTime(2026, 12, 31, 12)), isTrue);
      expect(isTrashExpired(e, DateTime(2026, 12, 31, 11)), isFalse);
    });
  });

  group('model', () {
    test('JSON keeps deletedAt; old backups without it load as live', () {
      final e = _entry('a', deletedAt: DateTime(2026, 12, 3));
      expect(DiaryEntry.fromJson(e.toJson()).deletedAt, DateTime(2026, 12, 3));

      final legacy = _entry('b').toJson()..remove('deletedAt');
      expect(DiaryEntry.fromJson(legacy).isDeleted, isFalse);
    });

    test('copyWith can change bornAt and restore', () {
      final e = _entry('a', deletedAt: DateTime(2026, 12, 3));
      expect(e.copyWith(bornAt: DateTime(2026, 1, 1)).bornAt, DateTime(2026, 1, 1));
      expect(e.copyWith(restore: true).isDeleted, isFalse);
      expect(e.copyWith(mood: 1).isDeleted, isTrue);
    });
  });

  group('drafts', () {
    final draft = EntryDraft(
      title: 'Чернетка',
      body: 'Текст 💖',
      tags: const ['life'],
      mood: 4,
      isPinned: true,
      remindAt: DateTime(2027, 1, 1, 9),
      bornAt: DateTime(2026, 12, 16, 22),
      savedAt: DateTime(2026, 12, 17, 8),
    );

    test('save / load / delete', () async {
      await DraftStore.save(EntryDraft.newKey, draft);
      final loaded = DraftStore.load(EntryDraft.newKey)!;
      expect(loaded.title, draft.title);
      expect(loaded.body, draft.body);
      expect(loaded.tags, draft.tags);
      expect(loaded.mood, 4);
      expect(loaded.isPinned, isTrue);
      expect(loaded.remindAt, draft.remindAt);
      expect(loaded.bornAt, draft.bornAt);

      await DraftStore.delete(EntryDraft.newKey);
      expect(DraftStore.load(EntryDraft.newKey), isNull);
    });

    test('missing draft is null', () {
      expect(DraftStore.load('nope'), isNull);
    });
  });
}
