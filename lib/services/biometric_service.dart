// lib/services/biometric_service.dart

import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// Обгортка над local_auth: лише біометрія (без PIN/пароля телефону —
/// інакше будь-хто, хто знає код телефону, відкрив би щоденник).
class BiometricService {
  static final _auth = LocalAuthentication();

  /// true, якщо на пристрої є сканер і зареєстровано хоча б один відбиток/обличчя.
  static Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      if (!await _auth.isDeviceSupported()) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (e) {
      debugPrint("⚠ Biometric check failed: $e");
      return false;
    }
  }

  /// Показує системний діалог. Помилки (скасовано, заблоковано, немає сканера) → false.
  static Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (e) {
      debugPrint("⚠ Biometric auth failed: $e");
      return false;
    }
  }
}
