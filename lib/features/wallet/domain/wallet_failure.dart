/// Typed business errors. The UI switches on these exhaustively (sealed).
sealed class WalletFailure implements Exception {
  const WalletFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class InvalidAmount extends WalletFailure {
  const InvalidAmount() : super('Amount must be greater than zero.');
}

class InsufficientFunds extends WalletFailure {
  const InsufficientFunds() : super('Insufficient funds.');
}

class SameAccount extends WalletFailure {
  const SameAccount() : super('Source and destination must differ.');
}

class CurrencyMismatch extends WalletFailure {
  const CurrencyMismatch() : super('Accounts use different currencies.');
}

class AccountNotFound extends WalletFailure {
  const AccountNotFound() : super('Account not found.');
}

class NetworkFailure extends WalletFailure {
  const NetworkFailure() : super('Network error. Please try again.');
}
