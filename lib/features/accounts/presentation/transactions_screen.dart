import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/async_view.dart';
import '../../../l10n/l10n.dart';
import '../domain/account.dart';
import '../domain/account_transaction.dart';
import 'accounts_view_model.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = transactionsViewModelProvider(account.id);
    final viewModel = ref.read(provider.notifier);
    final state = ref.watch(provider);
    final range = state.valueOrNull?.range;
    final dateFormat =
        DateFormat.yMMMd(Localizations.localeOf(context).toString());

    Future<void> pickRange() async {
      final now = DateTime.now();
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 2),
        lastDate: now,
      );
      if (picked != null) {
        await viewModel.applyRange(DateRange(picked.start, picked.end));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          if (range != null)
            IconButton(
              tooltip: l10n.clearFilter,
              onPressed: () => viewModel.applyRange(null),
              icon: const Icon(Icons.filter_alt_off),
            ),
          IconButton(
            tooltip: l10n.filterByDate,
            onPressed: pickRange,
            icon: const Icon(Icons.date_range),
          ),
        ],
      ),
      body: AsyncView(
        value: state,
        onRetry: () => viewModel.applyRange(range),
        data: (data) {
          if (data.items.isEmpty) {
            return Center(child: Text(l10n.noTransactions));
          }
          return NotificationListener<ScrollNotification>(
            // Infinite scroll: fetch the next page near the bottom.
            onNotification: (n) {
              // After a failure, wait for an explicit retry instead of looping.
              if (n.metrics.extentAfter < 300 && data.loadMoreError == null) {
                viewModel.loadMore();
              }
              return false;
            },
            child: ListView.builder(
              itemCount: data.items.length + 1,
              itemBuilder: (context, i) {
                if (i < data.items.length) {
                  return _TransactionTile(
                    tx: data.items[i],
                    dateFormat: dateFormat,
                  );
                }
                if (data.isLoadingMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (data.loadMoreError != null) {
                  return TextButton(
                    onPressed: viewModel.loadMore,
                    child: Text('${l10n.loadMoreFailed} ${l10n.retry}'),
                  );
                }
                return const SizedBox(height: 24);
              },
            ),
          );
        },
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx, required this.dateFormat});

  final AccountTransaction tx;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: CircleAvatar(
        child: Icon(tx.isDebit ? Icons.north_east : Icons.south_west),
      ),
      title: Text(tx.description),
      subtitle: Text(dateFormat.format(tx.bookedAt)),
      trailing: Text(
        tx.amount.toString(),
        style: TextStyle(
          color: tx.isDebit ? null : scheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
