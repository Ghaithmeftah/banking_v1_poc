import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main` with the loaded instance (and in tests with mocks).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override sharedPreferencesProvider'),
);

class AppSettings {
  const AppSettings({
    required this.locale,
    required this.themeMode,
    required this.biometricsEnabled,
  });

  /// null = follow the device language.
  final Locale? locale;
  final ThemeMode themeMode;
  final bool biometricsEnabled;
}

/// Non-sensitive UI preferences only. SharedPreferences is plain text on
/// disk, which is acceptable here and never used for credentials or data.
class SettingsViewModel extends Notifier<AppSettings> {
  static const _localeKey = 'settings.locale';
  static const _themeKey = 'settings.theme';
  static const _biometricsKey = 'settings.biometrics';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final code = _prefs.getString(_localeKey);
    return AppSettings(
      locale: code == null ? null : Locale(code),
      themeMode: ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)] ??
          ThemeMode.system,
      biometricsEnabled: _prefs.getBool(_biometricsKey) ?? true,
    );
  }

  Future<void> setLocale(Locale? locale) async {
    locale == null
        ? await _prefs.remove(_localeKey)
        : await _prefs.setString(_localeKey, locale.languageCode);
    ref.invalidateSelf();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
    ref.invalidateSelf();
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    await _prefs.setBool(_biometricsKey, enabled);
    ref.invalidateSelf();
  }
}

final settingsViewModelProvider =
    NotifierProvider<SettingsViewModel, AppSettings>(SettingsViewModel.new);
