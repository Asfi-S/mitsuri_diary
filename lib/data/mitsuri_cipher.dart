// lib/data/mitsuri_cipher.dart

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:encrypt/encrypt.dart';

class MitsuriCipher {
  static Future<_DerivedKey> deriveKey(String password,
      {int length = 32}) async {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));

    final algorithm = crypto.Pbkdf2(
      macAlgorithm: crypto.Hmac.sha256(),
      iterations: 15000,
      bits: length * 8,
    );

    final newKey = await algorithm.deriveKey(
      secretKey: crypto.SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    return _DerivedKey(
      key: await newKey.extractBytes(),
      salt: salt,
    );
  }

  static Future<List<int>> restoreKey(
      String password, List<int> salt,
      {int length = 32}) async {
    final algorithm = crypto.Pbkdf2(
      macAlgorithm: crypto.Hmac.sha256(),
      iterations: 15000,
      bits: length * 8,
    );

    final key = await algorithm.deriveKey(
      secretKey: crypto.SecretKey(utf8.encode(password)),
      nonce: salt,
    );

    return key.extractBytes();
  }

  static Future<Map<String, dynamic>> encryptJson(
      Map<String, dynamic> json, String password) async {
    final derived = await deriveKey(password);

    final key = Key(Uint8List.fromList(derived.key));
    final iv = IV.fromSecureRandom(16);

    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));

    final cipher = encrypter.encrypt(jsonEncode(json), iv: iv);

    return {
      "cipher": cipher.base64,
      "salt": base64Encode(derived.salt),
      "iv": iv.base64,
    };
  }

  static Future<Map<String, dynamic>> decryptJson(
      Map<String, dynamic> packet, String password) async {
    final cipherText = packet["cipher"];
    final salt = base64Decode(packet["salt"]);
    final iv = IV(base64Decode(packet["iv"]));

    final keyBytes = await restoreKey(password, salt);
    final key = Key(Uint8List.fromList(keyBytes));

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
