import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

sealed class PinResult {
  const PinResult();
}

class PinAccepted extends PinResult {
  const PinAccepted();
}

class PinRejected extends PinResult {
  const PinRejected(this.attemptsLeft);
  final int attemptsLeft;
}

class PinLockedOut extends PinResult {
  const PinLockedOut();
}

/// Device-local app PIN. Stores only a salted SHA-256 hash and the failed
/// attempt counter, both in Keystore/Keychain-backed secure storage.
///
/// shortcut: local verification only. The bank's existing PIN/login API
/// should be the source of truth once integrated; this guards app re-entry.
class PinService {
  PinService(this._storage, {Random? random})
      : _random = random ?? Random.secure();

  static const maxAttempts = 5;
  static const _hashKey = 'pin.hash';
  static const _saltKey = 'pin.salt';
  static const _failuresKey = 'pin.failures';
  static final _pinFormat = RegExp(r'^\d{4}$');

  final FlutterSecureStorage _storage;
  final Random _random;

  static bool isValidFormat(String pin) => _pinFormat.hasMatch(pin);

  Future<bool> hasPin() async => await _storage.read(key: _hashKey) != null;

  Future<void> setPin(String pin) async {
    if (!isValidFormat(pin)) throw ArgumentError('PIN must be 4 digits');
    final salt = base64Encode(List.generate(16, (_) => _random.nextInt(256)));
    await _storage.write(key: _saltKey, value: salt);
    await _storage.write(key: _hashKey, value: _hash(pin, salt));
    await _storage.write(key: _failuresKey, value: '0');
  }

  Future<PinResult> verify(String pin) async {
    final failures =
        int.tryParse(await _storage.read(key: _failuresKey) ?? '') ?? 0;
    if (failures >= maxAttempts) return const PinLockedOut();

    final salt = await _storage.read(key: _saltKey);
    final hash = await _storage.read(key: _hashKey);
    if (salt != null &&
        hash != null &&
        _constantTimeEquals(_hash(pin, salt), hash)) {
      await _storage.write(key: _failuresKey, value: '0');
      return const PinAccepted();
    }

    final now = failures + 1;
    await _storage.write(key: _failuresKey, value: '$now');
    return now >= maxAttempts
        ? const PinLockedOut()
        : PinRejected(maxAttempts - now);
  }

  /// Wipes the PIN; the user must set up again (in production, after
  /// re-authenticating with the bank).
  Future<void> reset() async {
    await _storage.delete(key: _hashKey);
    await _storage.delete(key: _saltKey);
    await _storage.delete(key: _failuresKey);
  }

  static String _hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

final pinServiceProvider = Provider<PinService>(
  (ref) => PinService(
    const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  ),
);
