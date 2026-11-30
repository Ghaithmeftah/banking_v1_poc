import '../../../core/money.dart';

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String fromAccountId;
  final String toAccountId;
  final Money amount;
  final DateTime createdAt;
  final String? note;
}
