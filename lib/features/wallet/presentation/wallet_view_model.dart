import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/account.dart';
import '../domain/transaction.dart';
import 'providers.dart';

class WalletState {
  const WalletState({required this.accounts, required this.transactions});

  final List<Account> accounts;
  final List<WalletTransaction> transactions;
}

/// ViewModel for the dashboard. Exposes `AsyncValue<WalletState>` so the View
/// renders loading / error / data without any business logic.
class WalletViewModel extends AsyncNotifier<WalletState> {
  @override
  Future<WalletState> build() => _load();

  Future<WalletState> _load() async {
    final repo = ref.read(walletRepositoryProvider);
    final (accounts, transactions) =
        await (repo.getAccounts(), repo.getTransactions()).wait;
    return WalletState(accounts: accounts, transactions: transactions);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<WalletState>().copyWithPrevious(state);
    state = await AsyncValue.guard(_load);
  }
}

final walletViewModelProvider =
    AsyncNotifierProvider<WalletViewModel, WalletState>(WalletViewModel.new);
