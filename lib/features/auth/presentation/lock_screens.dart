import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/pin_pad.dart';
import '../../../l10n/l10n.dart';
import '../../settings/settings_view_model.dart';
import '../domain/pin_service.dart';
import 'app_lock_view_model.dart';

/// Create + confirm a new PIN.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  String? _first;
  bool _mismatch = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: PinPad(
        key: ValueKey(_first == null),
        title: _first == null ? l10n.pinCreateTitle : l10n.pinConfirmTitle,
        message: _mismatch ? l10n.pinMismatch : null,
        isError: _mismatch,
        onCompleted: (pin) async {
          if (_first == null) {
            setState(() {
              _first = pin;
              _mismatch = false;
            });
          } else if (_first == pin) {
            await ref.read(appLockViewModelProvider.notifier).createPin(pin);
          } else {
            setState(() {
              _first = null;
              _mismatch = true;
            });
          }
        },
      ),
    );
  }
}

/// Unlock with PIN, or biometrics when enabled.
class PinEntryScreen extends ConsumerStatefulWidget {
  const PinEntryScreen({super.key});

  @override
  ConsumerState<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends ConsumerState<PinEntryScreen> {
  String? _message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final biometrics = ref.watch(settingsViewModelProvider).biometricsEnabled;
    return Scaffold(
      body: PinPad(
        title: l10n.pinEnterTitle,
        message: _message,
        isError: _message != null,
        footer: biometrics
            ? TextButton.icon(
                onPressed: () => ref
                    .read(appLockViewModelProvider.notifier)
                    .unlockWithBiometrics(l10n.unlockReason),
                icon: const Icon(Icons.fingerprint),
                label: Text(l10n.useBiometrics),
              )
            : null,
        onCompleted: (pin) async {
          final result = await ref
              .read(appLockViewModelProvider.notifier)
              .unlockWithPin(pin);
          if (!mounted) return;
          if (result case PinRejected(:final attemptsLeft)) {
            setState(() => _message = l10n.pinWrong(attemptsLeft));
          }
        },
      ),
    );
  }
}

class LockedOutScreen extends ConsumerWidget {
  const LockedOutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.gpp_bad_outlined,
                  size: 56, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 16),
              Text(l10n.pinLockedOutTitle,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(l10n.pinLockedOutBody, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => ref
                    .read(appLockViewModelProvider.notifier)
                    .resetAfterLockout(),
                child: Text(l10n.pinSetupAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
