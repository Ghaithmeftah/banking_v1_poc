import '../../../core/money.dart';
import '../domain/account.dart';
import '../domain/account_transaction.dart';
import '../domain/accounts_repository.dart';

/// Stand-in for the bank's account API, with server-style paging.
/// shortcut: generated demo data, replace with the OpenAPI-generated client
/// once staging access is granted.
class InMemoryAccountsRepository implements AccountsRepository {
  InMemoryAccountsRepository({
    List<Account>? accounts,
    List<AccountTransaction>? transactions,
    this.latency = const Duration(milliseconds: 400),
    DateTime? now,
  })  : _accounts = accounts ?? _defaultAccounts,
        _transactions =
            transactions ?? _demoTransactions(now ?? DateTime.now());

  static const _defaultAccounts = [
    Account(
      id: 'acc_current',
      name: 'Current account',
      iban: 'TN5910006035183598478831',
      balance: Money(250000, 'TND'),
    ),
    Account(
      id: 'acc_savings',
      name: 'Savings account',
      iban: 'TN5910006035183598470042',
      balance: Money(1200000, 'TND'),
    ),
  ];

  static List<AccountTransaction> _demoTransactions(DateTime now) {
    const merchants = ['Grocery', 'Fuel', 'Pharmacy', 'Restaurant', 'Salary'];
    return [
      for (var i = 0; i < 55; i++)
        AccountTransaction(
          id: 'tx_$i',
          accountId: 'acc_current',
          description: merchants[i % merchants.length],
          amount: Money(
            merchants[i % merchants.length] == 'Salary'
                ? 320000
                : -(1500 + i * 730),
            'TND',
          ),
          bookedAt: now.subtract(Duration(days: i)),
        ),
    ];
  }

  final Duration latency;
  final List<Account> _accounts;
  final List<AccountTransaction> _transactions;

  @override
  Future<List<Account>> getAccounts() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_accounts);
  }

  @override
  Future<TransactionPage> getTransactions(
    String accountId, {
    required int page,
    int pageSize = 20,
    DateRange? range,
  }) async {
    if (page < 0 || pageSize <= 0) throw ArgumentError('invalid page');
    await Future<void>.delayed(latency);
    final matching = _transactions
        .where((t) => t.accountId == accountId)
        .where((t) => range == null || range.contains(t.bookedAt))
        .toList()
      ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
    final start = page * pageSize;
    final end = (start + pageSize).clamp(0, matching.length);
    return TransactionPage(
      items: start >= matching.length ? const [] : matching.sublist(start, end),
      hasMore: end < matching.length,
    );
  }
}
