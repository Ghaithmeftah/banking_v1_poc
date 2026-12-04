# Banking V1 POC

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)
![State](https://img.shields.io/badge/state-Riverpod-5C6BC0)
![Architecture](https://img.shields.io/badge/architecture-MVVM%20%2B%20Clean-success)
![CI](https://github.com/Ghaithmeftah/banking_v1_poc/actions/workflows/ci.yml/badge.svg)

A technical proof of concept for a **customer-facing mobile banking app** in Flutter. It
replaces a legacy frontend and consumes the bank's existing backend APIs. It shows the
architecture, security posture and quality bar I would apply to the full V1 delivery.

> The backend is bank-owned, so every API here sits behind a repository interface with an
> in-memory implementation. Swapping in the real client (generated from the bank's OpenAPI
> specs) touches only the `data/` layer.

---

## Screenshots

| PIN lock | Accounts | Transactions | Card reveal | French + dark |
|---|---|---|---|---|
| <img src="docs/screenshots/pin.png" width="160"> | <img src="docs/screenshots/accounts.png" width="160"> | <img src="docs/screenshots/transactions.png" width="160"> | <img src="docs/screenshots/card_detail.png" width="160"> | <img src="docs/screenshots/cards_fr_dark.png" width="160"> |

*Card reveal:* PAN / CVV / expiry shown only after a fingerprint check, held in memory and
hidden automatically after 30 s. Without a verified biometric the app fails closed.

## What the POC covers

| V1 area | Implemented in this POC |
|---|---|
| **Authentication & session** | 4-digit app PIN (create + confirm), biometric unlock, **lockout after 5 wrong attempts**, **auto-lock after 60 s in background**, manual lock |
| **Cards** | Card list with **status filter**, card artwork, **freeze / unfreeze**, **PAN / CVV reveal behind biometric verification** with auto-hide |
| **Accounts & transactions** | Account list with masked IBAN, transaction history with **pagination (infinite scroll)** and **date-range filter** |
| **Profile & settings** | Language, theme (system / light / dark), biometric toggle |
| **Localization & appearance** | **English + French**, **light + dark** themes, Material 3 |
| **Application behaviour** | Loading / empty / error states with retry, **duplicate-submission prevention**, app lifecycle handling |

## Security by design

| Requirement | How it is enforced |
|---|---|
| No persistence of PAN / CVV / card PIN | `CardSecrets` is fetched on demand, held **in memory only**, and wiped after 30 s, when the app goes to background, or when the screen closes |
| No persistence of balances | Account and transaction data is always fetched; nothing financial is written to disk |
| Secure storage for credentials | PIN stored as a **salted SHA-256 hash** in Android Keystore / iOS Keychain (`flutter_secure_storage`); compared in constant time |
| No sensitive data in logs | `CardSecrets.toString()` and `Session.toString()` are redacted; UI errors are mapped to safe messages, so internal exceptions are never shown |
| Sensitive reveal needs re-verification | Biometric / device check before **every** reveal |
| Screen capture | `FLAG_SECURE` in release builds blocks screenshots, recording and app-switcher previews |
| Backup extraction | `android:allowBackup="false"` |
| Tokens never leave the device | iOS Keychain `first_unlock_this_device`, so nothing syncs to iCloud or restores onto another device |
| Duplicate submissions | Per-card in-flight guard; freeze/unfreeze are idempotent at repository level |

### Storage policy

| Data | Where |
|---|---|
| PIN hash, failed-attempt counter, session tokens | `flutter_secure_storage` (Keystore / Keychain) |
| Language, theme, biometric preference | `SharedPreferences`: non-sensitive by design |
| Balances, transactions, card data | **Never stored**: fetched on demand |

## Architecture

**MVVM + Clean Architecture**, organised by feature. Dependencies point inward only:

```
View  ──▶  ViewModel  ──▶  Repository (interface)  ◀──  Data source
(widgets)  (Riverpod)      (domain contract)            (in-memory now, OpenAPI client later)
```

```
lib/
├── app.dart                      # MaterialApp, theming, l10n, LockGate
├── core/
│   ├── money.dart                # Money value object: integer minor units, currency-safe
│   ├── security/                 # SecureSessionStorage, BiometricAuth abstraction
│   └── ui/                       # Reusable PinPad, AsyncView (loading/error/data)
├── features/
│   ├── auth/                     # PinService (domain), AppLockViewModel, lock screens
│   ├── accounts/                 # domain / data / presentation (paginated history)
│   ├── cards/                    # domain / data / presentation (freeze, secure reveal)
│   ├── settings/                 # language, theme, biometrics
│   └── home/                     # bottom-navigation shell
└── l10n/                         # app_en.arb, app_fr.arb (+ generated code)
```

- **Domain** is pure Dart: entities, `sealed` failures, repository contracts.
- **ViewModels** hold every rule: the double-submit guard, reveal timer, lockout, inactivity re-lock. Views only render state and forward intents.
- **Dependency inversion** through Riverpod providers: tests replace any repository, biometric prompt or storage with a fake in one line.

### Why Riverpod
Compile-safe dependency injection plus state management in one tool. `AsyncNotifier` and
`AsyncValue` model loading, error and data natively, and `ProviderContainer` overrides make
every ViewModel unit-testable without widgets.

## Testing

**36 automated tests**, all run in CI:

| Suite | Covers |
|---|---|
| `cards_test` | Status rules (blocked cards locked down), idempotent freeze, **double tap = one request**, filter, **failed biometrics never fetches secrets**, auto-hide, redaction |
| `accounts_test` | Pagination to the end without duplicates, newest-first order, date-range filter, IBAN masking |
| `app_lock_test` | PIN stored hashed (never plain), format validation, attempt countdown, **lockout**, counter reset, **inactivity re-lock threshold**, biometric unlock |
| `widget_test` | PIN setup → accounts, mismatch handling, **card masked until verified → revealed → hidden**, **full French UI** |
| `money_test`, `session_storage_test` | Exact money arithmetic, secure token round-trip and wipe |

## What is stubbed, and why

| Area | Status | Path to production |
|---|---|---|
| Backend APIs | In-memory repositories with simulated latency | Generate a typed client from the bank's OpenAPI specs (`openapi_generator` + `dio`), implement the same interfaces |
| Registration (card + OTP) | Not built | Depends on the bank's OTP / enrolment API contract |
| PIN verification | Local app-lock only | Bank login / PIN API becomes the source of truth |
| Card artwork, branding | Gradient placeholders | Bank-provided assets |
| PDF statement export | Not built | Server-side document if available, otherwise client-side generation |

## Run it

Prerequisites: Flutter 3.50+, an Android emulator or device.

```bash
git clone https://github.com/Ghaithmeftah/banking_v1_poc.git
cd banking_v1_poc
flutter pub get
flutter test
flutter run
```

On first launch, create any 4-digit PIN. To try biometrics on the emulator, enrol a
fingerprint in Android settings, then use **Extended controls → Fingerprint**.

## CI

GitHub Actions on every push and pull request: `dart format --set-exit-if-changed` →
`flutter analyze` → `flutter test --coverage`.

## Author

**Ghaith Mefteh**, Senior Flutter Developer. Shipping Flutter apps to Google Play and the
App Store since 2022.

- GitHub: [@Ghaithmeftah](https://github.com/Ghaithmeftah)
- Email: ghaithmeftah@gmail.com

## License

MIT. See [LICENSE](LICENSE).
