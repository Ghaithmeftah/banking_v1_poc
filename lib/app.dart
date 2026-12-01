import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/auth/presentation/app_lock_view_model.dart';
import 'features/auth/presentation/lock_screens.dart';
import 'features/home/home_shell.dart';
import 'features/settings/settings_view_model.dart';
import 'l10n/l10n.dart';

class BankingApp extends ConsumerWidget {
  const BankingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsViewModelProvider);
    const seed = Color(0xFF1A237E);

    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      // material_ui's own delegates: the gen-l10n defaults still point at the
      // pre-3.47 flutter_localizations types, which material_ui widgets
      // can't find (crashes in any non-English locale).
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      themeMode: settings.themeMode,
      theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const LockGate(),
    );
  }
}

/// Routes the whole app through the lock state: nothing behind it is
/// built until the user is unlocked.
class LockGate extends ConsumerWidget {
  const LockGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(appLockViewModelProvider)) {
      AsyncData(value: LockStatus.unlocked) => const HomeShell(),
      AsyncData(value: LockStatus.needsSetup) => const PinSetupScreen(),
      AsyncData(value: LockStatus.locked) => const PinEntryScreen(),
      AsyncData(value: LockStatus.lockedOut) => const LockedOutScreen(),
      AsyncError() => const PinSetupScreen(),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}
