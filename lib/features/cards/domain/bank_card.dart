enum CardStatus { active, frozen, blocked }

enum CardType { debit, credit, prepaid }

/// Card as listed to the user. Holds only the masked PAN: the full PAN,
/// CVV and PIN are fetched on demand as [CardSecrets] and never stored.
class BankCard {
  const BankCard({
    required this.id,
    required this.productName,
    required this.last4,
    required this.type,
    required this.status,
  });

  final String id;
  final String productName;
  final String last4;
  final CardType type;
  final CardStatus status;

  String get maskedPan => '**** **** **** $last4';

  bool get canFreeze => status == CardStatus.active;
  bool get canUnfreeze => status == CardStatus.frozen;

  BankCard copyWith({CardStatus? status}) => BankCard(
        id: id,
        productName: productName,
        last4: last4,
        type: type,
        status: status ?? this.status,
      );
}

/// Sensitive card data. Lives in memory only, for as long as it is on screen.
class CardSecrets {
  const CardSecrets(
      {required this.pan, required this.cvv, required this.expiry});

  final String pan;
  final String cvv;
  final String expiry;

  // Never let secrets reach logs, crash reports or debug prints.
  @override
  String toString() => 'CardSecrets(<redacted>)';
}
