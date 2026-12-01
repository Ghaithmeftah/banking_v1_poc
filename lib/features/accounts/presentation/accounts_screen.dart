import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/async_view.dart';
import '../../../l10n/l10n.dart';
import 'accounts_view_model.dart';
import 'transactions_screen.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navAccounts)),
      body: AsyncView(
        value: ref.watch(accountsViewModelProvider),
        onRetry: () => ref.read(accountsViewModelProvider.notifier).refresh(),
        data: (accounts) => RefreshIndicator(
          onRefresh: () =>
              ref.read(accountsViewModelProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final account in accounts)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.account_balance),
                    title: Text(account.name),
                    subtitle: Text(account.maskedIban),
                    trailing: Text(
                      account.balance.toString(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TransactionsScreen(account: account),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
