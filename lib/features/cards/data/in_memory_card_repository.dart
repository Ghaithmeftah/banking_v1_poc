import '../domain/bank_card.dart';
import '../domain/card_failure.dart';
import '../domain/card_repository.dart';

/// Stand-in for the bank's card API (latency + server-side state rules).
/// shortcut: in-memory only, replace with the OpenAPI-generated client once
/// staging access is granted.
class InMemoryCardRepository implements CardRepository {
  InMemoryCardRepository({
    List<BankCard>? seed,
    this.latency = const Duration(milliseconds: 400),
  }) : _cards = {for (final c in seed ?? _defaultSeed) c.id: c};

  static const _defaultSeed = [
    BankCard(
      id: 'card_1',
      productName: 'Visa Classic',
      last4: '4821',
      type: CardType.debit,
      status: CardStatus.active,
    ),
    BankCard(
      id: 'card_2',
      productName: 'Mastercard Gold',
      last4: '7710',
      type: CardType.credit,
      status: CardStatus.frozen,
    ),
    BankCard(
      id: 'card_3',
      productName: 'Prepaid Travel',
      last4: '0093',
      type: CardType.prepaid,
      status: CardStatus.blocked,
    ),
  ];

  final Duration latency;
  final Map<String, BankCard> _cards;

  @override
  Future<List<BankCard>> getCards() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_cards.values);
  }

  @override
  Future<BankCard> freeze(String cardId) =>
      _transition(cardId, from: CardStatus.active, to: CardStatus.frozen);

  @override
  Future<BankCard> unfreeze(String cardId) =>
      _transition(cardId, from: CardStatus.frozen, to: CardStatus.active);

  Future<BankCard> _transition(
    String cardId, {
    required CardStatus from,
    required CardStatus to,
  }) async {
    await Future<void>.delayed(latency);
    final card = _cards[cardId];
    if (card == null) throw const CardNotFound();
    if (card.status == to) return card; // idempotent: retry is harmless
    if (card.status != from) throw const InvalidCardState();
    return _cards[cardId] = card.copyWith(status: to);
  }

  @override
  Future<CardSecrets> revealSecrets(String cardId) async {
    await Future<void>.delayed(latency);
    final card = _cards[cardId];
    if (card == null) throw const CardNotFound();
    if (card.status == CardStatus.blocked) throw const InvalidCardState();
    return CardSecrets(
      pan: '5300 1200 3400 ${card.last4}',
      cvv: '123',
      expiry: '12/29',
    );
  }
}
