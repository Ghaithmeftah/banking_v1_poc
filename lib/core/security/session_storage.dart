import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Authenticated session tokens. Sensitive: must never be written to
/// SharedPreferences / NSUserDefaults (plain-text XML/plist on disk).
class Session {
  const Session({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  // Hide secrets from logs and crash reports.
  @override
  String toString() => 'Session(expiresAt: $expiresAt, tokens: <redacted>)';
}

abstract interface class SessionStorage {
  Future<void> save(Session session);

  /// Returns null when no session exists or stored data is incomplete/corrupt.
  Future<Session?> read();

  Future<void> clear();
}

/// Backed by Android Keystore (EncryptedSharedPreferences) and iOS Keychain.
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              // ThisDeviceOnly: tokens never sync to iCloud or restore on another device.
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  static const _accessKey = 'session.access_token';
  static const _refreshKey = 'session.refresh_token';
  static const _expiresKey = 'session.expires_at';

  @override
  Future<void> save(Session session) async {
    await _storage.write(key: _accessKey, value: session.accessToken);
    await _storage.write(key: _refreshKey, value: session.refreshToken);
    await _storage.write(
      key: _expiresKey,
      value: session.expiresAt.toUtc().toIso8601String(),
    );
  }

  @override
  Future<Session?> read() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    final expires =
        DateTime.tryParse(await _storage.read(key: _expiresKey) ?? '');
    if (access == null || refresh == null || expires == null) {
      // A partial write (e.g. app killed mid-save) is treated as logged out.
      await clear();
      return null;
    }
    return Session(
        accessToken: access, refreshToken: refresh, expiresAt: expires);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _expiresKey);
  }
}

final sessionStorageProvider =
    Provider<SessionStorage>((ref) => SecureSessionStorage());
