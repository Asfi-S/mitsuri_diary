import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mitsuri_diary/data/asfin_memory.dart';
import 'package:mitsuri_diary/data/mitsuri_restore.dart';
import 'package:mitsuri_diary/models/diary_entry.dart';
import 'package:mitsuri_diary/services/celestium_chest.dart';
import 'package:mitsuri_diary/services/notification_service.dart';

DiaryEntry _entry(String id, String text) => DiaryEntry(
      luminId: id,
      chronicleText: text,
      bornAt: DateTime(2025, 1, 1),
      tunedAt: DateTime(2025, 1, 1),
    );

Future<Uint8List> _zipBackup(List<DiaryEntry> entries, String password) async {
  final json = jsonEncode(entries.map((e) => e.toJson()).toList());
  final enc = await CelestiumChest().encryptBackup(json, password);
  final archive = Archive()..addFile(ArchiveFile('backup.mitsu', enc.length, enc));
  return Uint8List.fromList(ZipEncoder().encode(archive)!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('mitsuri_test');
    Hive.init(dir.path);
    await AsfinMemory.initWithKey(List<int>.generate(32, (i) => i));
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  setUp(() async {
    await AsfinMemory.clear();
    await AsfinMemory.save(_entry('existing', 'Old entry'));
  });

  test('correct password replaces entries', () async {
    final bytes = await _zipBackup(
        [_entry('a', 'From backup A'), _entry('b', 'From backup B')], 'pw');

    final count = await MitsuriRestore.importBackupBytes(bytes, 'pw');

    expect(count, 2);
    expect(AsfinMemory.getAll().map((e) => e.luminId).toSet(), {'a', 'b'});
  });

  test('wrong password throws and keeps existing entries', () async {
    final bytes = await _zipBackup([_entry('a', 'A')], 'pw');

    await expectLater(
      MitsuriRestore.importBackupBytes(bytes, 'WRONG'),
      throwsA(isA<RestoreException>()
          .having((e) => e.error, 'error', RestoreError.wrongPassword)),
    );
    expect(AsfinMemory.getAll().single.luminId, 'existing');
  });

  test('garbage file throws badFile and keeps existing entries', () async {
    await expectLater(
      MitsuriRestore.importBackupBytes(Uint8List.fromList([1, 2, 3, 4]), 'pw'),
      throwsA(isA<RestoreException>()
          .having((e) => e.error, 'error', RestoreError.badFile)),
    );
    expect(AsfinMemory.getAll().single.luminId, 'existing');
  });

  test('reminder ids are stable and positive', () {
    final id = reminderIdFor('1700000000000');
    expect(id, reminderIdFor('1700000000000'));
    expect(id, isNonNegative);
    expect(id, lessThanOrEqualTo(0x7FFFFFFF));
    expect(reminderIdFor('1700000000001'), isNot(id));
  });
}
