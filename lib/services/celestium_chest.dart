// lib/services/celestium_chest.dart

import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CelestiumChest {
  static const _keyCipher = 'celestium_cipher_key';
  static const _keyPin = 'celestium_pin_code';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  // -------------------------------------------------------------
  // AES-ключ для Hive
  // -------------------------------------------------------------
  Future<List<int>> getOrCreateCipherKey() async {
    final stored = await _secure.read(key: _keyCipher);
    if (stored != null) {
      return base64Decode(stored);
    }

    final key = List<int>.generate(32, (_) => Random.secure().nextInt(256));

    await _secure.write(
      key: _keyCipher,
      value: base64Encode(key),
    );

    return key;
  }

  // -------------------------------------------------------------
  // PBKDF2 для пароля бекапу
  // -------------------------------------------------------------
  Future<List<int>> _deriveKey(String password, List<int> salt) async {
    final pbkdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 150000,
      bits: 256,
    );

    final key = await pbkdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    return await key.extractBytes();
  }

  // -------------------------------------------------------------
  // ШИФРУВАННЯ БЕКАПУ
  // -------------------------------------------------------------
  Future<List<int>> encryptBackup(String json, String password) async {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final derivedKey = await _deriveKey(password, salt);

    final aes = AesGcm.with256bits();
    final secretKey = SecretKey(derivedKey);
    final nonce = List<int>.generate(12, (_) => Random.secure().nextInt(256));

    final encrypted = await aes.encrypt(
      utf8.encode(json),
      secretKey: secretKey,
      nonce: nonce,
    );

    return [
      ...salt,
      ...nonce,
      ...encrypted.cipherText,
      ...encrypted.mac.bytes,
    ];
  }

  // -------------------------------------------------------------
  // РОЗШИФРУВАННЯ БЕКАПУ
  // -------------------------------------------------------------
  Future<String> decryptBackup(List<int> data, String password) async {
    final salt = data.sublist(0, 16);
    final nonce = data.sublist(16, 28);
    final mac = data.sublist(data.length - 16);
    final cipher = data.sublist(28, data.length - 16);

    final derivedKey = await _deriveKey(password, salt);

    final aes = AesGcm.with256bits();
    final secretKey = SecretKey(derivedKey);

    final clear = await aes.decrypt(
      SecretBox(cipher, nonce: nonce, mac: Mac(mac)),
      secretKey: secretKey,
    );

    return utf8.decode(clear);
  }

  // -------------------------------------------------------------
  // PIN-код
  // -------------------------------------------------------------
  Future<void> savePin(String pin) async {
    await _secure.write(key: _keyPin, value: pin);
  }

  Future<String?> loadPin() async {
    return _secure.read(key: _keyPin);
  }

  Future<void> clearPin() async {
    await _secure.delete(key: _keyPin);
  }
}
