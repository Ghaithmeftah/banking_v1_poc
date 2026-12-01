import 'account.dart';
import 'account_transaction.dart';

/// Contract for the bank's existing account APIs. Read-only in V1:
/// balances and history are always fetched, never persisted on device.
abstract interface class AccountsRepository {
  Future<List<Account>> getAccounts();

  /// [page] is zero-based. Results are newest first.
  Future<TransactionPage> getTransactions(
    String accountId, {
    required int page,
    int pageSize = 20,
    DateRange? range,
  });
}
