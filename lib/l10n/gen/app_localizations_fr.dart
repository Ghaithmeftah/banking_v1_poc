// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Banque';

  @override
  String get navAccounts => 'Comptes';

  @override
  String get navCards => 'Cartes';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorGeneric => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get errorCardNotFound => 'Carte introuvable.';

  @override
  String get errorInvalidCardState =>
      'Cette action n\'est pas disponible pour cette carte.';

  @override
  String get errorVerificationFailed => 'Vérification échouée ou annulée.';

  @override
  String get recentTransactions => 'Opérations';

  @override
  String get noTransactions => 'Aucune opération sur cette période.';

  @override
  String get filterByDate => 'Filtrer par date';

  @override
  String get clearFilter => 'Effacer le filtre';

  @override
  String get loadMoreFailed => 'Impossible de charger plus d\'opérations.';

  @override
  String get filterAll => 'Toutes';

  @override
  String get statusActive => 'Active';

  @override
  String get statusFrozen => 'Gelée';

  @override
  String get statusBlocked => 'Bloquée';

  @override
  String get noCards => 'Aucune carte ne correspond à ce filtre.';

  @override
  String get freezeCard => 'Geler la carte';

  @override
  String get unfreezeCard => 'Dégeler la carte';

  @override
  String get cardFrozen => 'Carte gelée';

  @override
  String get cardUnfrozen => 'Carte dégelée';

  @override
  String get showCardDetails => 'Afficher les détails';

  @override
  String get hideCardDetails => 'Masquer';

  @override
  String get revealReason =>
      'Vérifiez votre identité pour afficher les détails de la carte';

  @override
  String get cardNumber => 'Numéro de carte';

  @override
  String get cvv => 'CVV';

  @override
  String get expiry => 'Expiration';

  @override
  String autoHideNotice(int seconds) {
    return 'Les détails se masquent automatiquement après $seconds secondes.';
  }

  @override
  String get pinCreateTitle => 'Créez votre code PIN à 4 chiffres';

  @override
  String get pinConfirmTitle => 'Confirmez votre code PIN';

  @override
  String get pinEnterTitle => 'Saisissez votre code PIN';

  @override
  String get pinMismatch => 'Les codes ne correspondent pas. Réessayez.';

  @override
  String pinWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code incorrect. $count tentatives restantes.',
      one: 'Code incorrect. 1 tentative restante.',
    );
    return '$_temp0';
  }

  @override
  String get pinLockedOutTitle => 'Trop de tentatives';

  @override
  String get pinLockedOutBody =>
      'Pour votre sécurité, votre code PIN a été désactivé. Créez-en un nouveau pour continuer.';

  @override
  String get pinSetupAgain => 'Créer un nouveau code PIN';

  @override
  String get useBiometrics => 'Utiliser la biométrie';

  @override
  String get unlockReason => 'Déverrouillez votre application bancaire';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue de l\'appareil';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get biometricUnlock => 'Déverrouillage biométrique';

  @override
  String get lockNow => 'Verrouiller maintenant';
}
