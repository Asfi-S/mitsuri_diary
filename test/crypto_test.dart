import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitsuri_diary/services/celestium_chest.dart';

void main() {
  final chest = CelestiumChest();

  group('backup encryption', () {
    test('round trip with header v1', () async {
      const json = '[{"luminId":"1","chronicleText":"Привіт 💖"}]';
      final data = await chest.encryptBackup(json, 'secret');

      expect(ascii.decode(data.sublist(0, 4)), 'MTSU');
      expect(data[4], backupFormatVersion);
      expect(await chest.decryptBackup(data, 'secret'), json);
    });

    test('wrong password throws', () async {
      final data = await chest.encryptBackup('[]', 'secret');
      expect(chest.decryptBackup(data, 'nope'), throwsA(anything));
    });

    test('tampered data throws (GCM authentication)', () async {
      final data = List<int>.from(await chest.encryptBackup('[1,2,3]', 'secret'));
      data[data.length - 20] ^= 0xFF;
      expect(chest.decryptBackup(data, 'secret'), throwsA(anything));
    });

    test('legacy backups (no header) still decrypt', () async {
      // Формат версії 1.0: salt(16) | nonce(12) | cipher | mac(16), 150k ітерацій
      final salt = List<int>.generate(16, (i) => i);
      final nonce = List<int>.generate(12, (i) => 100 + i);
      final key = await Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 150000, bits: 256)
          .deriveKey(secretKey: SecretKey(utf8.encode('old-pass')), nonce: salt);
      final box = await AesGcm.with256bits()
          .encrypt(utf8.encode('[]'), secretKey: key, nonce: nonce);
      final legacy = [...salt, ...nonce, ...box.cipherText, ...box.mac.bytes];

      expect(await chest.decryptBackup(legacy, 'old-pass'), '[]');
    });

    test('too short data throws', () {
      expect(chest.decryptBackup([1, 2, 3], 'x'), throwsA(anything));
    });
  });

  group('PIN hashing', () {
    test('hash verifies only the right PIN', () async {
      final stored = await CelestiumChest.hashPin('1234');
      expect(stored, isNot(contains('1234')));
      expect(CelestiumChest.isLegacyPin(stored), isFalse);
      expect(await CelestiumChest.verifyPinHash('1234', stored), isTrue);
      expect(await CelestiumChest.verifyPinHash('4321', stored), isFalse);
    });

    test('same PIN gives different hashes (random salt)', () async {
      expect(await CelestiumChest.hashPin('1111'),
          isNot(await CelestiumChest.hashPin('1111')));
    });

    test('legacy plaintext PIN still verifies (for migration)', () async {
      expect(CelestiumChest.isLegacyPin('2580'), isTrue);
      expect(await CelestiumChest.verifyPinHash('2580', '2580'), isTrue);
      expect(await CelestiumChest.verifyPinHash('0000', '2580'), isFalse);
    });

    test('constantTimeEquals', () {
      expect(CelestiumChest.constantTimeEquals([1, 2, 3], [1, 2, 3]), isTrue);
      expect(CelestiumChest.constantTimeEquals([1, 2, 3], [1, 2, 4]), isFalse);
      expect(CelestiumChest.constantTimeEquals([1, 2], [1, 2, 3]), isFalse);
    });
  });
}
