# Fintech Wallet

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.4+-0175C2?logo=dart)
![State](https://img.shields.io/badge/state-Riverpod-5C6BC0)
![Architecture](https://img.shields.io/badge/architecture-MVVM%20%2B%20Clean-success)
![CI](https://github.com/ghaithmeftah/fintech_wallet/actions/workflows/ci.yml/badge.svg)

A Flutter wallet app showing how I structure **fintech mobile apps for production**:
MVVM with Riverpod, clean layering, SOLID, safe money handling, and test coverage on the
business rules that matter most.

---

## Features

- **Dashboard**: account balances and recent transactions, pull-to-refresh, loading and error states with retry
- **Internal transfers**: account pickers, amount validation, optional note, success feedback
- **Typed errors**: insufficient funds, invalid amount, same account, currency mismatch, network failure
- **Light and dark themes** with Material 3

## Architecture

**MVVM + Clean Architecture**, organised by feature. Dependencies only point inward:

```
View  ──▶  ViewModel  ──▶  Use case  ──▶  Repository (interface)  ◀──  Data source
(widgets)  (Riverpod)      (rules)        (domain contract)            (API / fake)
```

```
lib/
├── core/
│   ├── money.dart                        # Money value object (integer minor units)
│   └── security/session_storage.dart     # Tokens in Keystore / Keychain, never SharedPreferences
└── features/wallet/
    ├── domain/                           # Pure Dart: no Flutter, no I/O
    │   ├── account.dart
    │   ├── transaction.dart
    │   ├── wallet_failure.dart           # sealed class of business errors
    │   ├── wallet_repository.dart        # abstraction the app depends on
    │   └── transfer_funds.dart           # use case holding the transfer rules
    ├── data/
    │   └── in_memory_wallet_repository.dart
    └── presentation/
        ├── providers.dart                # dependency injection (composition root)
        ├── wallet_view_model.dart        # AsyncNotifier<WalletState>
        ├── transfer_view_model.dart      # submission state + safeguards
        ├── wallet_screen.dart
        └── transfer_screen.dart
```

| Layer | Responsibility | Depends on |
|---|---|---|
| **Domain** | Entities, business rules, contracts | Nothing |
| **Data** | Implements the repository (API, cache, fake) | Domain |
| **Presentation** | ViewModels expose `AsyncValue` state; Views render it | Domain |

### SOLID in practice

- **S**: `TransferFunds` owns the transfer rules. Views only render, and ViewModels only coordinate.
- **O**: new data sources (REST, cache) are added as new `WalletRepository` implementations without editing existing code.
- **L**: any `WalletRepository` implementation works in place of another; the tests rely on this.
- **I**: the repository contract only exposes what the wallet feature uses.
- **D**: use cases and ViewModels depend on the `WalletRepository` interface. The concrete class is wired in one place (`providers.dart`).

## Fintech safeguards

| Risk | Safeguard |
|---|---|
| Floating-point rounding (`0.1 + 0.2 != 0.3`) | `Money` stores **integer minor units**, never `double` |
| Double charge on retry or timeout | **Idempotency key** per transfer; the backend replays instead of re-executing |
| Double tap on "Send" | ViewModel ignores submits while in flight; button disabled |
| Stale or tampered client data | Use case validates for UX; **repository re-validates** authoritatively |
| Mixed currencies | `Money` arithmetic throws on currency mismatch |
| Unclear errors | `sealed WalletFailure` gives exhaustive, user-readable messages |
| Token theft from device storage | Tokens are kept in **`flutter_secure_storage`** (Android Keystore / iOS Keychain), **never `SharedPreferences`**, which is plain-text XML/plist |
| Tokens restored to another device | iOS Keychain uses `first_unlock_this_device`, so tokens never sync to iCloud or restore from a backup |
| Corrupt or partial session | An incomplete session is wiped and treated as logged out |
| Secrets in logs | `Session.toString()` redacts tokens |

### Storage policy

| Data | Where |
|---|---|
| Access / refresh tokens, PIN, anything identifying | `SecureSessionStorage` (`flutter_secure_storage`) |
| Theme, language, onboarding seen | `SharedPreferences` is fine here |
| Balances, transactions | Not persisted; always fetched from the backend |

## Why Riverpod

- Dependency injection and state management in one compile-safe tool, with no `BuildContext` lookups.
- `AsyncNotifier` and `AsyncValue` model loading, error and data natively, which suits MVVM ViewModels.
- `ProviderContainer` overrides make ViewModels unit-testable without pumping widgets or using a mocking library.

## Testing

```
test/
├── money_test.dart           # parsing, exact arithmetic, currency safety, formatting
├── transfer_funds_test.dart  # transfer rules, atomicity, idempotency, server-side re-check
├── view_models_test.dart     # ViewModel flows with an overridden repository
└── session_storage_test.dart # secure round-trip, wipe on partial data, token redaction
```

The tests focus on where money can go wrong: validation, double execution, and stale client state.

## Getting started

Prerequisites: Flutter 3.22+ (Dart 3.4+).

```bash
git clone https://github.com/ghaithmeftah/fintech_wallet.git
cd fintech_wallet
flutter create . --platforms=android,ios   # generates native folders
flutter pub get
flutter test
flutter run
```

## Continuous integration

GitHub Actions runs on every push and pull request:

1. `dart format --set-exit-if-changed`
2. `flutter analyze` (strict casts and raw types)
3. `flutter test --coverage`

## Roadmap

- [ ] REST repository with `dio`, DTO mapping, retry with exponential backoff
- [x] Secure session storage (`flutter_secure_storage`)
- [ ] Biometric lock (`local_auth`), `FLAG_SECURE` on sensitive screens, `android:allowBackup="false"`
- [ ] `go_router` navigation with deep links
- [ ] Localisation (Arabic, French, English) with RTL support
- [ ] Flavors (dev / staging / prod)
- [ ] Release automation with Fastlane to Play Console internal track and TestFlight

## Author

**Ghaith Mefteh**, Senior Flutter Developer
Building and shipping Flutter apps since 2022, with apps published on Google Play and the App Store.

- GitHub: [@ghaithmeftah](https://github.com/ghaithmeftah)
- Email: ghaithmeftah@gmail.com

## License

MIT. See [LICENSE](LICENSE).
