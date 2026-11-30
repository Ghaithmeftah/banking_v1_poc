import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'transfer_screen.dart';
import 'wallet_view_model.dart';

/// View: renders WalletViewModel state. No business logic here.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Wallet')),
      floatingActionButton: wallet.hasValue
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TransferScreen()),
              ),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Transfer'),
            )
          : null,
      body: wallet.when(
        skipLoadingOnRefresh: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$error'),
              TextButton(
                onPressed: () =>
                    ref.read(walletViewModelProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (state) => RefreshIndicator(
          onRefresh: () => ref.read(walletViewModelProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final account in state.accounts)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_wallet),
                    title: Text(account.name),
                    trailing: Text(
                      account.balance.toString(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text('Recent transactions',
                  style: Theme.of(context).textTheme.titleMedium),
              if (state.transactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No transactions yet.'),
                ),
              for (final tx in state.transactions)
                ListTile(
                  leading: const Icon(Icons.north_east),
                  title:
                      Text(tx.note?.isNotEmpty == true ? tx.note! : 'Transfer'),
                  subtitle: Text('${tx.fromAccountId} -> ${tx.toAccountId}'),
                  trailing: Text(tx.amount.toString()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
