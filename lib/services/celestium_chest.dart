// lib/services/celestium_chest.dart

import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Результат перевірки PIN.
class PinCheck {
  final bool ok;

  /// > 0, якщо через забагато помилок вводити PIN тимчасово не можна.
  final Duration lockedFor;

  const PinCheck._(this.ok, this.lockedFor);

  static const success = PinCheck._(true, Duration.zero);
  static const wrong = PinCheck._(false, Duration.zero);
  factory PinCheck.locked(Duration d) => PinCheck._(false, d);

  bool get isLocked => lockedFor > Duration.zero;
}

class CelestiumChest {
  static const _keyCipher = 'celestium_cipher_key';
  static const _keyPin = 'celestium_pin_code';
  static const _keyPinFails = 'celestium_pin_fails';
  static const _keyPinLockUntil = 'celestium_pin_lock_until';
  static const _keyBiometric = 'celestium_biometric';

  /// Скільки помилок PIN дозволено без затримки.
  static const maxFreeAttempts = 5;

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  // -------------------------------------------------------------
  // AES-ключ для Hive
  // -------------------------------------------------------------

  /// Повертає ключ шифрування бази. `created == true` означає, що ключа
  /// не було і згенеровано новий (перший запуск або ключ втрачено).
  Future<({List<int> key, bool created})> getOrCreateCipherKey() async {
    final stored = await _secure.read(key: _keyCipher);
    if (stored != null) {
      return (key: base64Decode(stored), created: false);
    }

    final key = randomBytes(32);
    await _secure.write(key: _keyCipher, value: base64Encode(key));
    return (key: key, created: true);
  }

  // -------------------------------------------------------------
  // БЕКАП (усе важке — в окремому ізоляті, щоб UI не зависав)
  // -------------------------------------------------------------

  Future<List<int>> encryptBackup(String json, String password) =>
      compute(_encryptBackupTask, (json, password));

  /// Кидає виняток, якщо пароль невірний або дані пошкоджені.
  Future<String> decryptBackup(List<int> data, String password) =>
      compute(_decryptBackupTask, (data, password));

  // -------------------------------------------------------------
  // PIN-код (зберігається як PBKDF2-хеш, не відкритим текстом)
  // -------------------------------------------------------------

  Future<void> savePin(String pin) async {
    await _secure.write(key: _keyPin, value: await hashPin(pin));
    await _resetAttempts();
  }

  Future<bool> hasPin() async => (await _secure.read(key: _keyPin)) != null;

  Future<void> clearPin() async {
    await _secure.delete(key: _keyPin);
    await _secure.delete(key: _keyBiometric); // без PIN відбиток не має сенсу
    await _resetAttempts();
  }

  // -------------------------------------------------------------
  // Вхід за відбитком / Face ID (лише як доповнення до PIN)
  // -------------------------------------------------------------

  Future<bool> isBiometricEnabled() async =>
      (await _secure.read(key: _keyBiometric)) == '1';

  Future<void> setBiometricEnabled(bool on) async {
    if (on) {
      await _secure.write(key: _keyBiometric, value: '1');
    } else {
      await _secure.delete(key: _keyBiometric);
    }
  }

  /// Успішний вхід іншим способом (відбиток) — скидає лічильник помилок PIN.
  Future<void> markUnlocked() => _resetAttempts();

  /// Скільки ще чекати до наступної спроби (Duration.zero — можна вводити).
  Future<Duration> pinLockRemaining() async {
    final until = int.tryParse(await _secure.read(key: _keyPinLockUntil) ?? '');
    if (until == null) return Duration.zero;
    final left = until - DateTime.now().millisecondsSinceEpoch;
    return left > 0 ? Duration(milliseconds: left) : Duration.zero;
  }

  /// Перевіряє PIN з урахуванням ліміту спроб. Лічильник зберігається
  /// в secure storage, тож перезапуск застосунку його не скидає.
  Future<PinCheck> checkPin(String pin) async {
    final lock = await pinLockRemaining();
    if (lock > Duration.zero) return PinCheck.locked(lock);

    final stored = await _secure.read(key: _keyPin);
    if (stored == null) return PinCheck.success;

    if (await verifyPinHash(pin, stored)) {
      // Міграція: старий PIN відкритим текстом → хеш
      if (isLegacyPin(stored)) {
        await _secure.write(key: _keyPin, value: await hashPin(pin));
      }
      await _resetAttempts();
      return PinCheck.success;
    }

    final fails = (int.tryParse(await _secure.read(key: _keyPinFails) ?? '') ?? 0) + 1;
    await _secure.write(key: _keyPinFails, value: '$fails');

    if (fails >= maxFreeAttempts) {
      // 30 с, 60 с, 120 с … максимум 15 хв
      final seconds = min(30 * pow(2, fails - maxFreeAttempts), 900).toInt();
      final until = DateTime.now().add(Duration(seconds: seconds));
      await _secure.write(key: _keyPinLockUntil, value: '${until.millisecondsSinceEpoch}');
      return PinCheck.locked(Duration(seconds: seconds));
    }
    return PinCheck.wrong;
  }

  Future<void> _resetAttempts() async {
    await _secure.delete(key: _keyPinFails);
    await _secure.delete(key: _keyPinLockUntil);
  }

  // -------------------------------------------------------------
  // Чисті функції (без secure storage) — легко тестувати
  // -------------------------------------------------------------

  static const _pinPrefix = 'pbkdf2v1';
  static const _pinIterations = 60000;

  static Future<String> hashPin(String pin) async {
    final salt = randomBytes(16);
    final hash = await compute(_pbkdf2Task, (pin, salt, _pinIterations));
    return '$_pinPrefix:$_pinIterations:${base64Encode(salt)}:${base64Encode(hash)}';
  }

  static bool isLegacyPin(String stored) => !stored.startsWith('$_pinPrefix:');

  static Future<bool> verifyPinHash(String pin, String stored) async {
    if (isLegacyPin(stored)) {
      return constantTimeEquals(utf8.encode(pin), utf8.encode(stored));
    }
    final parts = stored.split(':');
    if (parts.length != 4) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null) return false;
    final salt = base64Decode(parts[2]);
    final expected = base64Decode(parts[3]);
    final actual = await compute(_pbkdf2Task, (pin, salt, iterations));
    return constantTimeEquals(actual, expected);
  }

  static bool constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static List<int> randomBytes(int n) {
    final rnd = Random.secure();
    return List<int>.generate(n, (_) => rnd.nextInt(256));
  }
}

// ===============================================================
// Формат бекапу
//
// v1:     "MTSU" | version(1) | iterations(4, BE) | salt(16) | nonce(12) | cipher | mac(16)
// legacy: salt(16) | nonce(12) | cipher | mac(16)   (150 000 ітерацій)
//
// Шифрування — AES-256-GCM, ключ — PBKDF2-HMAC-SHA256 від пароля.
// ===============================================================

const _backupMagic = [0x4D, 0x54, 0x53, 0x55]; // "MTSU"
const backupFormatVersion = 1;
const _backupIterations = 150000;
const _legacyIterations = 150000;

Future<List<int>> _pbkdf2Task((String, List<int>, int) args) async {
  final (password, salt, iterations) = args;
  final pbkdf = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: 256,
  );
  final key = await pbkdf.deriveKey(
    secretKey: SecretKey(utf8.encode(password)),
    nonce: salt,
  );
  return key.extractBytes();
}

Future<List<int>> _encryptBackupTask((String, String) args) async {
  final (json, password) = args;

  final salt = CelestiumChest.randomBytes(16);
  final nonce = CelestiumChest.randomBytes(12);
  final derived = await _pbkdf2Task((password, salt, _backupIterations));

  final box = await AesGcm.with256bits().encrypt(
    utf8.encode(json),
    secretKey: SecretKey(derived),
    nonce: nonce,
  );

  final iter = ByteData(4)..setUint32(0, _backupIterations);

  return Uint8List.fromList([
    ..._backupMagic,
    backupFormatVersion,
    ...iter.buffer.asUint8List(),
    ...salt,
    ...nonce,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

Future<String> _decryptBackupTask((List<int>, String) args) async {
  var (data, password) = args;
  var iterations = _legacyIterations;

  final hasHeader = data.length >= 9 &&
      data[0] == _backupMagic[0] &&
      data[1] == _backupMagic[1] &&
      data[2] == _backupMagic[2] &&
      data[3] == _backupMagic[3];

  if (hasHeader) {
    final version = data[4];
    if (version != 1) {
      throw FormatException('Unsupported backup version: $version');
    }
    iterations = ByteData.sublistView(Uint8List.fromList(data.sublist(5, 9))).getUint32(0);
    data = data.sublist(9);
  }

  if (data.length < 44) throw const FormatException('Backup too short');

  final salt = data.sublist(0, 16);
  final nonce = data.sublist(16, 28);
  final mac = data.sublist(data.length - 16);
  final cipher = data.sublist(28, data.length - 16);

  final derived = await _pbkdf2Task((password, salt, iterations));

  final clear = await AesGcm.with256bits().decrypt(
    SecretBox(cipher, nonce: nonce, mac: Mac(mac)),
    secretKey: SecretKey(derived),
  );

  return utf8.decode(clear);
}
