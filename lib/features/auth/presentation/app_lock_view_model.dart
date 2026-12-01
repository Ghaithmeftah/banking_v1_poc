import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_auth.dart';
import '../../settings/settings_view_model.dart';
import '../domain/pin_service.dart';

enum LockStatus { needsSetup, locked, unlocked, lockedOut }

/// Injectable clock so inactivity timing is testable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Time in background after which the app re-locks.
final inactivityTimeoutProvider =
    Provider<Duration>((ref) => const Duration(seconds: 60));

/// Gatekeeper for the whole app: PIN setup, unlock, lockout and
/// re-locking after the app has been in the background too long.
class AppLockViewModel extends AsyncNotifier<LockStatus> {
  DateTime? _hiddenAt;

  @override
  Future<LockStatus> build() async {
    final listener = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    ref.onDispose(listener.dispose);
    final hasPin = await ref.read(pinServiceProvider).hasPin();
    return hasPin ? LockStatus.locked : LockStatus.needsSetup;
  }

  Future<void> createPin(String pin) async {
    await ref.read(pinServiceProvider).setPin(pin);
    state = const AsyncData(LockStatus.unlocked);
  }

  /// Returns the result so the View can show attempts left.
  Future<PinResult> unlockWithPin(String pin) async {
    final result = await ref.read(pinServiceProvider).verify(pin);
    state = AsyncData(switch (result) {
      PinAccepted() => LockStatus.unlocked,
      PinRejected() => LockStatus.locked,
      PinLockedOut() => LockStatus.lockedOut,
    });
    return result;
  }

  Future<bool> unlockWithBiometrics(String reason) async {
    if (state.valueOrNull != LockStatus.locked) return false;
    if (!ref.read(settingsViewModelProvider).biometricsEnabled) return false;
    final ok = await ref.read(biometricAuthProvider).authenticate(reason);
    if (ok) state = const AsyncData(LockStatus.unlocked);
    return ok;
  }

  void lock() {
    if (state.valueOrNull == LockStatus.unlocked) {
      state = const AsyncData(LockStatus.locked);
    }
  }

  /// After lockout the PIN is wiped and must be set up again.
  Future<void> resetAfterLockout() async {
    await ref.read(pinServiceProvider).reset();
    state = const AsyncData(LockStatus.needsSetup);
  }

  void _onHide() => _hiddenAt = ref.read(clockProvider)();

  void _onShow() {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null) return;
    final away = ref.read(clockProvider)().difference(hiddenAt);
    if (away >= ref.read(inactivityTimeoutProvider)) lock();
  }

  @visibleForTesting
  void simulateBackground(Duration away) {
    _onHide();
    _hiddenAt = _hiddenAt!.subtract(away);
    _onShow();
  }
}

final appLockViewModelProvider =
    AsyncNotifierProvider<AppLockViewModel, LockStatus>(AppLockViewModel.new);
