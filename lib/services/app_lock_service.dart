import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:local_auth/local_auth.dart';
import 'package:taskflow/core/enums/task_enums.dart';
import 'package:taskflow/data/models/app_settings.dart';

class AppLockService {
  AppLockService._();
  static final AppLockService instance = AppLockService._();

  final _auth = LocalAuthentication();
  DateTime? _lastUnlock;

  String hashPin(String pin) => sha256.convert(utf8.encode(pin)).toString();

  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock TaskFlow',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  bool verifyPin(String pin, AppSettings settings) {
    if (settings.pinHash == null) return false;
    return hashPin(pin) == settings.pinHash;
  }

  bool shouldLock(AppSettings settings) {
    if (settings.lockMethod == LockMethod.none) return false;
    if (_lastUnlock == null) return true;

    switch (settings.autoLockDuration) {
      case AutoLockDuration.immediately:
        return true;
      case AutoLockDuration.oneMinute:
        return DateTime.now().difference(_lastUnlock!) >
            const Duration(minutes: 1);
      case AutoLockDuration.fiveMinutes:
        return DateTime.now().difference(_lastUnlock!) >
            const Duration(minutes: 5);
    }
  }

  void unlock() => _lastUnlock = DateTime.now();

  void lock() => _lastUnlock = null;
}
