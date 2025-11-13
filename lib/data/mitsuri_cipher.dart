// lib/data/mitsuri_cipher.dart

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:encrypt/encrypt.dart';

/// MitsuriCipher — сакральний шифр Асфінії.
/// Використовується для:
///  • шифрування бекапів (.mitsu)
///  • розшифрування бекапів
///
/// Hive вже шифрує базу, але MitsuriCipher шифрує файли експорту.
class MitsuriCipher {
  // ----------------------------------------------------------
  // PBKDF2 → AES ключ
  // ----------------------------------------------------------

  static _DerivedKey deriveKey(String password, {int length = 32}) {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));

    final pbkdf2 = crypto.Pbkdf2(
      macAlgorithm: crypto.Hmac.sha256(),
      iterations: 15000,
      bits: length * 8,
    );

    final keyBytes = pbkdf2.deriveKey(
      secretKey: crypto.SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    return _DerivedKey(
      key: keyBytes,
      salt: salt,
    );
  }

  /// Відновлення ключа зі збереженої солі
  static List<int> restoreKey(String password, List<int> salt,
      {int length = 32}) {
    final pbkdf2 = crypto.Pbkdf2(
      macAlgorithm: crypto.Hmac.sha256(),
      iterations: 15000,
      bits: length * 8,
    );

    return pbkdf2.deriveKey(
      secretKey: crypto.SecretKey(utf8.encode(password)),
      nonce: salt,
    );
  }

  // ----------------------------------------------------------
  // AES-256 CBC шифрування
  // ----------------------------------------------------------

  static Map<String, dynamic> encryptJson(
      Map<String, dynamic> data, String password) {
    final derived = deriveKey(password);

    final key = Key(Uint8List.fromList(derived.key));
    final iv = IV.fromSecureRandom(16);

    final encrypter = Encrypter(
      AES(key, mode: AESMode.cbc),
    );

    final encrypted = encrypter.encrypt(
      jsonEncode(data),
      iv: iv,
    );

    return {
      'cipher': encrypted.base64,
      'salt': base64Encode(derived.salt),
      'iv': iv.base64,
    };
  }

  static Map<String, dynamic> decryptJson(
      Map<String, dynamic> packet, String password) {
    final cipherText = packet['cipher'];
    final salt = base64Decode(packet['salt']);
    final ivBytes = base64Decode(packet['iv']);

    final keyBytes = restoreKey(password, salt);
    final key = Key(Uint8List.fromList(keyBytes));
    final iv = IV(ivBytes);

    final encrypter = Encrypter(
      AES(key, mode: AESMode.cbc),
    );

    final decrypted = encrypter.decrypt64(
      cipherText,
      iv: iv,
    );

    return jsonDecode(decrypted);
  }
}

/// Допоміжна структура
class _DerivedKey {
  final List<int> key;
  final List<int> salt;

  _DerivedKey({
    required this.key,
    required this.salt,
  });
}
