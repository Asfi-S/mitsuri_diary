// lib/data/mitsuri_cipher.dart

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:encrypt/encrypt.dart';

class MitsuriCipher {
  static Future<_DerivedKey> deriveKey(
      String password, {
        int length = 32,
      }) async {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));

    final algorithm = crypto.Pbkdf2(
      macAlgorithm: crypto.Hmac.sha256(),
      iterations: 15000,
      bits: length * 8,
    );

    final secret = crypto.SecretKey(utf8.encode(password));
    final newKey = await algorithm.deriveKey(
      secretKey: secret,
      nonce: salt,
    );

    final keyBytes = await newKey.extractBytes();

    return _DerivedKey(key: keyBytes, salt: salt);
  }

  static Future<List<int>> restoreKey(
      String password,
      List<int> salt, {
        int length = 32,
      }) async {
    final algorithm = crypto.Pbkdf2(
      macAlgorithm: crypto.Hmac.sha256(),
      iterations: 15000,
      bits: length * 8,
    );

    final secret = crypto.SecretKey(utf8.encode(password));
    final newKey = await algorithm.deriveKey(
      secretKey: secret,
      nonce: salt,
    );

    return await newKey.extractBytes();
  }

  static Future<Map<String, dynamic>> encryptJson(
      Map<String, dynamic> data,
      String password,
      ) async {
    final derived = await deriveKey(password);

    final key = Key(Uint8List.fromList(derived.key));
    final iv = IV.fromSecureRandom(16);

    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(jsonEncode(data), iv: iv);

    return {
      'cipher': encrypted.base64,
      'salt': base64Encode(derived.salt),
      'iv': iv.base64,
    };
  }

  static Future<Map<String, dynamic>> decryptJson(
      Map<String, dynamic> packet,
      String password,
      ) async {
    final cipherText = packet['cipher'] as String;
    final salt = base64Decode(packet['salt']);
    final ivBytes = base64Decode(packet['iv']);

    final keyBytes = await restoreKey(password, salt);

    final key = Key(Uint8List.fromList(keyBytes));
    final iv = IV(ivBytes);

    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final decrypted = encrypter.decrypt64(cipherText, iv: iv);

    return jsonDecode(decrypted);
  }
}

class _DerivedKey {
  final List<int> key;
  final List<int> salt;
  _DerivedKey({required this.key, required this.salt});
}
