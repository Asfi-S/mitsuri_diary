// lib/services/celestium_chest.dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CelestiumChest {
  static const _keyCipher = 'celestium_cipher_key';
  static const _keyPin = 'celestium_pin_code';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  /// Створити або завантажити AES ключ (32 байти / 256-bit)
  Future<List<int>> getOrCreateCipherKey() async {
    final stored = await _secure.read(key: _keyCipher);

    if (stored != null) {
      // Декодуємо Base64 → оригінальні байти AES-ключа
      return base64Decode(stored);
    }

    // Генеруємо новий 256-бітний ключ
    final key = List<int>.generate(32, (_) => Random.secure().nextInt(256));

    // Зберігаємо у Base64 (безпечний формат для байтів)
    await _secure.write(
      key: _keyCipher,
      value: base64Encode(key),
    );

    return key;
  }

  /// Збереження PIN
  Future<void> savePin(String pin) async {
    await _secure.write(key: _keyPin, value: pin);
  }

  /// Завантаження PIN
  Future<String?> loadPin() async {
    return _secure.read(key: _keyPin);
  }

  /// Очистити PIN
  Future<void> clearPin() async {
    await _secure.delete(key: _keyPin);
  }

  /// ⚠ УВАГА: видалення ключа зробить дані недоступними!
  Future<void> wipeAll() async {
    await _secure.delete(key: _keyCipher);
    await _secure.delete(key: _keyPin);
  }
}
