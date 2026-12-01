import 'bank_card.dart';

/// Contract for the bank's existing card APIs. The app depends on this,
/// never on a concrete HTTP client.
abstract interface class CardRepository {
  Future<List<BankCard>> getCards();

  Future<BankCard> freeze(String cardId);

  Future<BankCard> unfreeze(String cardId);

  /// Fetched fresh each time and never cached by the implementation.
  Future<CardSecrets> revealSecrets(String cardId);
}
