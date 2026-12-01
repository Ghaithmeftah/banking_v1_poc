// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Banking';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get navCards => 'Cards';

  @override
  String get navSettings => 'Settings';

  @override
  String get retry => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorCardNotFound => 'Card not found.';

  @override
  String get errorInvalidCardState =>
      'This action is not available for this card.';

  @override
  String get errorVerificationFailed => 'Verification failed or was cancelled.';

  @override
  String get recentTransactions => 'Transactions';

  @override
  String get noTransactions => 'No transactions for this period.';

  @override
  String get filterByDate => 'Filter by date';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get loadMoreFailed => 'Could not load more transactions.';

  @override
  String get filterAll => 'All';

  @override
  String get statusActive => 'Active';

  @override
  String get statusFrozen => 'Frozen';

  @override
  String get statusBlocked => 'Blocked';

  @override
  String get noCards => 'No cards match this filter.';

  @override
  String get freezeCard => 'Freeze card';

  @override
  String get unfreezeCard => 'Unfreeze card';

  @override
  String get cardFrozen => 'Card frozen';

  @override
  String get cardUnfrozen => 'Card unfrozen';

  @override
  String get showCardDetails => 'Show card details';

  @override
  String get hideCardDetails => 'Hide';

  @override
  String get revealReason => 'Verify your identity to view card details';

  @override
  String get cardNumber => 'Card number';

  @override
  String get cvv => 'CVV';

  @override
  String get expiry => 'Expiry';

  @override
  String autoHideNotice(int seconds) {
    return 'Details hide automatically after $seconds seconds.';
  }

  @override
  String get pinCreateTitle => 'Create your 4-digit PIN';

  @override
  String get pinConfirmTitle => 'Confirm your PIN';

  @override
  String get pinEnterTitle => 'Enter your PIN';

  @override
  String get pinMismatch => 'PINs do not match. Try again.';

  @override
  String pinWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong PIN. $count attempts left.',
      one: 'Wrong PIN. 1 attempt left.',
    );
    return '$_temp0';
  }

  @override
  String get pinLockedOutTitle => 'Too many attempts';

  @override
  String get pinLockedOutBody =>
      'For your security, your PIN has been disabled. Set up a new one to continue.';

  @override
  String get pinSetupAgain => 'Set up a new PIN';

  @override
  String get useBiometrics => 'Use biometrics';

  @override
  String get unlockReason => 'Unlock your banking app';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get biometricUnlock => 'Biometric unlock';

  @override
  String get lockNow => 'Lock app now';
}
