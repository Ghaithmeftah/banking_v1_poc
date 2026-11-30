import '../../../core/money.dart';
import 'account.dart';
import 'transaction.dart';

/// Abstraction the domain depends on (Dependency Inversion).
/// Swap the fake for a REST/gRPC implementation without touching UI or use cases.
abstract interface class WalletRepository {
  Future<List<Account>> getAccounts();

  Future<List<WalletTransaction>> getTransactions();

  /// Must be atomic and idempotent: the same [idempotencyKey] never moves
  /// money twice (protects against double taps and network retries).
  Future<WalletTransaction> transfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required String idempotencyKey,
    String? note,
  });
}
