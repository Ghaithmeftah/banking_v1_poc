import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/in_memory_accounts_repository.dart';
import '../domain/account.dart';
import '../domain/account_transaction.dart';
import '../domain/accounts_repository.dart';

final accountsRepositoryProvider =
    Provider<AccountsRepository>((ref) => InMemoryAccountsRepository());

class AccountsViewModel extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() =>
      ref.read(accountsRepositoryProvider).getAccounts();

  Future<void> refresh() async {
    state = const AsyncLoading<List<Account>>().copyWithPrevious(state);
    state = await AsyncValue.guard(
        ref.read(accountsRepositoryProvider).getAccounts);
  }
}

final accountsViewModelProvider =
    AsyncNotifierProvider<AccountsViewModel, List<Account>>(
        AccountsViewModel.new);

class TransactionsState {
  const TransactionsState({
    required this.items,
    required this.hasMore,
    required this.nextPage,
    this.range,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<AccountTransaction> items;
  final bool hasMore;
  final int nextPage;
  final DateRange? range;
  final bool isLoadingMore;
  final Object? loadMoreError;

  TransactionsState copyWith({
    List<AccountTransaction>? items,
    bool? hasMore,
    int? nextPage,
    bool? isLoadingMore,
    Object? loadMoreError,
  }) =>
      TransactionsState(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        nextPage: nextPage ?? this.nextPage,
        range: range,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: loadMoreError,
      );
}

/// ViewModel for one account's history: first page, infinite scroll,
/// date-range filter. A failed "load more" keeps already loaded items.
class TransactionsViewModel
    extends AutoDisposeFamilyAsyncNotifier<TransactionsState, String> {
  @override
  Future<TransactionsState> build(String accountId) => _firstPage(null);

  Future<TransactionsState> _firstPage(DateRange? range) async {
    final page = await ref
        .read(accountsRepositoryProvider)
        .getTransactions(arg, page: 0, range: range);
    return TransactionsState(
      items: page.items,
      hasMore: page.hasMore,
      nextPage: 1,
      range: range,
    );
  }

  Future<void> applyRange(DateRange? range) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _firstPage(range));
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await ref.read(accountsRepositoryProvider).getTransactions(
            arg,
            page: current.nextPage,
            range: current.range,
          );
      state = AsyncData(current.copyWith(
        items: [...current.items, ...page.items],
        hasMore: page.hasMore,
        nextPage: current.nextPage + 1,
        isLoadingMore: false,
      ));
    } catch (e) {
      state =
          AsyncData(current.copyWith(isLoadingMore: false, loadMoreError: e));
    }
  }
}

final transactionsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<TransactionsViewModel, TransactionsState, String>(
  TransactionsViewModel.new,
);
