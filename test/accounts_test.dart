import 'package:banking_poc/core/money.dart';
import 'package:banking_poc/features/accounts/data/in_memory_accounts_repository.dart';
import 'package:banking_poc/features/accounts/domain/account_transaction.dart';
import 'package:banking_poc/features/accounts/presentation/accounts_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 1, 12);
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(overrides: [
      accountsRepositoryProvider.overrideWithValue(
        InMemoryAccountsRepository(latency: Duration.zero, now: now),
      ),
    ]);
    addTearDown(container.dispose);
    container.listen(transactionsViewModelProvider('acc_current'), (_, __) {});
  });

  TransactionsState state() =>
      container.read(transactionsViewModelProvider('acc_current')).requireValue;

  test('pages of 20 are appended until the end', () async {
    await container.read(transactionsViewModelProvider('acc_current').future);
    final vm =
        container.read(transactionsViewModelProvider('acc_current').notifier);
    expect(state().items, hasLength(20));
    expect(state().hasMore, isTrue);

    await vm.loadMore();
    await vm.loadMore();
    expect(state().items, hasLength(55));
    expect(state().hasMore, isFalse);
    expect(state().items.map((t) => t.id).toSet(), hasLength(55),
        reason: 'no duplicates across pages');

    await vm.loadMore(); // no-op at the end
    expect(state().items, hasLength(55));
  });

  test('history is newest first', () async {
    await container.read(transactionsViewModelProvider('acc_current').future);
    final dates = state().items.map((t) => t.bookedAt).toList();
    final newestFirst = [...dates]..sort((a, b) => b.compareTo(a));
    expect(dates, orderedEquals(newestFirst));
  });

  test('date range filter narrows results and resets paging', () async {
    await container.read(transactionsViewModelProvider('acc_current').future);
    await container
        .read(transactionsViewModelProvider('acc_current').notifier)
        .applyRange(DateRange(now.subtract(const Duration(days: 6)), now));

    expect(state().items, hasLength(7));
    expect(state().hasMore, isFalse);
    expect(state().range, isNotNull);
  });

  test('DateRange rejects end before start', () {
    expect(() => DateRange(now, now.subtract(const Duration(days: 1))),
        throwsArgumentError);
  });

  test('accounts mask the IBAN', () async {
    final accounts = await container.read(accountsViewModelProvider.future);
    expect(accounts.first.maskedIban, '•••• 8831');
    expect(accounts.first.balance, const Money(250000, 'TND'));
  });
}
