import 'package:banking_poc/features/auth/domain/pin_service.dart';
import 'package:banking_poc/features/auth/presentation/app_lock_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PinService', () {
    late PinService pins;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      pins = PinService(const FlutterSecureStorage());
    });

    test('stores a salted hash, never the PIN itself', () async {
      await pins.setPin('1234');
      final stored = await const FlutterSecureStorage().readAll();
      expect(stored.values, isNot(contains('1234')));
      expect(stored['pin.hash'], hasLength(64));
    });

    test('rejects malformed PINs', () {
      expect(() => pins.setPin('12a4'), throwsArgumentError);
      expect(() => pins.setPin('12345'), throwsArgumentError);
    });

    test('counts down attempts and locks out after 5', () async {
      await pins.setPin('1234');
      for (var left = 4; left >= 1; left--) {
        final r = await pins.verify('0000');
        expect((r as PinRejected).attemptsLeft, left);
      }
      expect(await pins.verify('0000'), isA<PinLockedOut>());
      // Even the right PIN is refused once locked out.
      expect(await pins.verify('1234'), isA<PinLockedOut>());
    });

    test('a correct PIN resets the failure counter', () async {
      await pins.setPin('1234');
      await pins.verify('0000');
      await pins.verify('0000');
      expect(await pins.verify('1234'), isA<PinAccepted>());
      expect((await pins.verify('0000') as PinRejected).attemptsLeft, 4);
    });
  });

  group('AppLockViewModel', () {
    late ProviderContainer container;
    late FakeBiometricAuth biometrics;

    setUp(() async {
      biometrics = FakeBiometricAuth();
      container = ProviderContainer(
          overrides: await testOverrides(biometrics: biometrics));
      addTearDown(container.dispose);
    });

    AppLockViewModel vm() => container.read(appLockViewModelProvider.notifier);
    Future<LockStatus> status() =>
        container.read(appLockViewModelProvider.future);

    test('first launch requires PIN setup, then unlocks', () async {
      expect(await status(), LockStatus.needsSetup);
      await vm().createPin('2580');
      expect(await status(), LockStatus.unlocked);
    });

    test('re-locks only after the inactivity timeout', () async {
      await status();
      await vm().createPin('2580');

      vm().simulateBackground(const Duration(seconds: 10));
      expect(await status(), LockStatus.unlocked);

      vm().simulateBackground(const Duration(seconds: 61));
      expect(await status(), LockStatus.locked);
    });

    test('biometric unlock respects the setting and the result', () async {
      await status();
      await vm().createPin('2580');
      vm().lock();

      biometrics.result = false;
      expect(await vm().unlockWithBiometrics('r'), isFalse);
      expect(await status(), LockStatus.locked);

      biometrics.result = true;
      expect(await vm().unlockWithBiometrics('r'), isTrue);
      expect(await status(), LockStatus.unlocked);
    });

    test('lockout wipes the PIN and returns to setup', () async {
      await status();
      await vm().createPin('2580');
      vm().lock();
      for (var i = 0; i < PinService.maxAttempts; i++) {
        await vm().unlockWithPin('0000');
      }
      expect(await status(), LockStatus.lockedOut);

      await vm().resetAfterLockout();
      expect(await status(), LockStatus.needsSetup);
    });
  });
}
