import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Abstraction over the platform biometric prompt so features and tests
/// never depend on `local_auth` directly.
abstract interface class BiometricAuth {
  Future<bool> isAvailable();

  /// Returns true only when the user passed the biometric/device check.
  Future<bool> authenticate(String reason);
}

class LocalBiometricAuth implements BiometricAuth {
  LocalBiometricAuth([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason);
    } on Exception {
      // Lockout, no enrolment, cancelled by the system: all mean "not verified".
      return false;
    }
  }
}

final biometricAuthProvider =
    Provider<BiometricAuth>((ref) => LocalBiometricAuth());
