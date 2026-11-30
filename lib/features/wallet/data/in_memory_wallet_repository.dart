import '../../../core/money.dart';
import '../domain/account.dart';
import '../domain/transaction.dart';
import '../domain/wallet_failure.dart';
import '../domain/wallet_repository.dart';

/// Offline implementation simulating a backend (latency, server-side checks,
/// idempotency). shortcut: in-memory only, replace with an API-backed
/// repository (dio + DTO mapping) when a real backend exists.
class InMemoryWalletRepository implements WalletRepository {
  InMemoryWalletRepository({
    List<Account>? seed,
    this.latency = const Duration(milliseconds: 400),
  }) : _accounts = {
          for (final a in seed ?? _defaultSeed) a.id: a,
        };

  static const _defaultSeed = [
    Account(
        id: 'acc_main', name: 'Main account', balance: Money(250000, 'TND')),
    Account(id: 'acc_savings', name: 'Savings', balance: Money(1200000, 'TND')),
  ];

  final Duration latency;
  final Map<String, Account> _accounts;
  final List<WalletTransaction> _transactions = [];
  final Map<String, WalletTransaction> _byIdempotencyKey = {};

  @override
  Future<List<Account>> getAccounts() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_accounts.values);
  }

  @override
  Future<List<WalletTransaction>> getTransactions() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_transactions.reversed);
  }

  @override
  Future<WalletTransaction> transfer({
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required String idempotencyKey,
    String? note,
  }) async {
    await Future<void>.delayed(latency);

    final replay = _byIdempotencyKey[idempotencyKey];
    if (replay != null) return replay;

    final from = _accounts[fromAccountId];
    final to = _accounts[toAccountId];
    if (from == null || to == null) throw const AccountNotFound();
    // Server re-validates: never trust client-side checks alone.
    if (amount.compareTo(from.balance) > 0) throw const InsufficientFunds();

    // No await between read and write, so this block is atomic on Dart's event loop.
    _accounts[from.id] = from.copyWith(balance: from.balance - amount);
    _accounts[to.id] = to.copyWith(balance: to.balance + amount);
    final tx = WalletTransaction(
      id: 'tx_${_transactions.length + 1}',
      fromAccountId: from.id,
      toAccountId: to.id,
      amount: amount,
      createdAt: DateTime.now(),
      note: note,
    );
    _transactions.add(tx);
    _byIdempotencyKey[idempotencyKey] = tx;
    return tx;
  }
}
