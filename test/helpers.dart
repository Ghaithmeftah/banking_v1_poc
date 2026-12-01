import 'package:banking_poc/core/security/biometric_auth.dart';
import 'package:banking_poc/features/accounts/data/in_memory_accounts_repository.dart';
import 'package:banking_poc/features/accounts/presentation/accounts_view_model.dart';
import 'package:banking_poc/features/cards/data/in_memory_card_repository.dart';
import 'package:banking_poc/features/cards/presentation/cards_view_model.dart';
import 'package:banking_poc/features/settings/settings_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeBiometricAuth implements BiometricAuth {
  FakeBiometricAuth({this.result = true});

  bool result;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> authenticate(String reason) async {
    calls++;
    return result;
  }
}

/// Fresh, isolated platform mocks + zero-latency fakes for every test.
Future<List<Override>> testOverrides({
  BiometricAuth? biometrics,
  Map<String, Object> prefs = const {},
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(instance),
    biometricAuthProvider.overrideWithValue(biometrics ?? FakeBiometricAuth()),
    cardRepositoryProvider
        .overrideWithValue(InMemoryCardRepository(latency: Duration.zero)),
    accountsRepositoryProvider
        .overrideWithValue(InMemoryAccountsRepository(latency: Duration.zero)),
  ];
}
