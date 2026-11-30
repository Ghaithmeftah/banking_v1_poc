import '../../../core/money.dart';
import 'account.dart';
import 'transaction.dart';
import 'wallet_failure.dart';
import 'wallet_repository.dart';

/// Use case: the business rules for a transfer live here, in one place,
/// not in widgets or the repository (Single Responsibility).
class TransferFunds {
  const TransferFunds(this._repository);

  final WalletRepository _repository;

  /// Pure validation, reusable by the UI for instant feedback.
  static WalletFailure? validate({
    required Account from,
    required Account to,
    required Money amount,
  }) {
    if (from.id == to.id) return const SameAccount();
    if (from.balance.currency != to.balance.currency ||
        amount.currency != from.balance.currency) {
      return const CurrencyMismatch();
    }
    if (!amount.isPositive) return const InvalidAmount();
    if (amount.compareTo(from.balance) > 0) return const InsufficientFunds();
    return null;
  }

  Future<WalletTransaction> call({
    required Account from,
    required Account to,
    required Money amount,
    required String idempotencyKey,
    String? note,
  }) async {
    // async: validation failures surface as a failed Future, never a sync throw.
    final failure = validate(from: from, to: to, amount: amount);
    if (failure != null) throw failure;
    return _repository.transfer(
      fromAccountId: from.id,
      toAccountId: to.id,
      amount: amount,
      idempotencyKey: idempotencyKey,
      note: note,
    );
  }
}
