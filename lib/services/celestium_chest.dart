// lib/services/celestium_chest.dart
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// CelestiumChest — священна скриня Асфінії.
/// Вона зберігає:
/// - єдиний AES-ключ для шифрування локальної бази
/// - PIN/пароль для розблокування Mitsuri Notes
///
/// Усе зберігається у системному Secure Storage (шифрування Android/iOS).
class CelestiumChest {
  static const _keyCipher = 'celestium_cipher_key';
  static const _keyPin = 'celestium_pin_code';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  /// Отримати існуючий AES-ключ або створити новий.
  Future<List<int>> getOrCreateCipherKey() async {
    final raw = await _secure.read(key: _keyCipher);

    if (raw != null) {
      // повертаємо існуючий ключ
      return raw.codeUnits;
    }

    // Генеруємо новий 256-бітний (32 байти) ключ
    final rng = Random.secure();
    final key = List<int>.generate(32, (_) => rng.nextInt(256));

    await _secure.write(
      key: _keyCipher,
      value: String.fromCharCodes(key),
    );

    return key;
  }

  /// Зберегти PIN або пароль користувача.
  Future<void> savePin(String pin) async {
    await _secure.write(key: _keyPin, value: pin);
  }

  /// Завантажити PIN, якщо він існує.
  Future<String?> loadPin() async {
    return await _secure.read(key: _keyPin);
  }

  /// Видалити PIN (корисно якщо користувач вимкнув блокування).
  Future<void> clearPin() async {
    await _secure.delete(key: _keyPin);
  }

  /// Повністю очистити скриню (і ключ, і PIN)
  /// ⚠ Ключ НЕБЕЗПЕЧНО видаляти — дані в Hive стануть нерозшифровувані!
  Future<void> wipeAll() async {
    await _secure.delete(key: _keyCipher);
    await _secure.delete(key: _keyPin);
  }
}
