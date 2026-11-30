import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/account.dart';
import 'transfer_view_model.dart';
import 'wallet_view_model.dart';

/// View: form state (controllers, selection) stays local; submission state
/// and rules live in TransferViewModel.
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _fromId;
  String? _toId;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(walletViewModelProvider).valueOrNull?.accounts ??
        const <Account>[];
    final submission = ref.watch(transferViewModelProvider);

    ref.listen(transferViewModelProvider, (_, next) {
      if (next.valueOrNull == true) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Transfer completed')));
        Navigator.of(context).pop();
      }
    });

    // Resolve by id so selections always show fresh balances.
    Account? byId(String? id) => accounts.where((a) => a.id == id).firstOrNull;
    final from = byId(_fromId) ?? accounts.firstOrNull;
    final to = byId(_toId) ?? (accounts.length > 1 ? accounts[1] : null);

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AccountPicker(
            label: 'From',
            accounts: accounts,
            value: from,
            onChanged: (id) => setState(() => _fromId = id),
          ),
          const SizedBox(height: 12),
          _AccountPicker(
            label: 'To',
            accounts: accounts,
            value: to,
            onChanged: (id) => setState(() => _toId = id),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('amountField'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              suffixText: from?.balance.currency,
              helperText: from == null ? null : 'Available: ${from.balance}',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 80,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          if (submission.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${submission.error}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            onPressed: submission.isLoading || from == null || to == null
                ? null
                : () => ref.read(transferViewModelProvider.notifier).submit(
                      from: from,
                      to: to,
                      rawAmount: _amount.text,
                      note: _note.text.trim(),
                    ),
            child: submission.isLoading
                ? const SizedBox.square(
                    dimension: 20, child: CircularProgressIndicator())
                : const Text('Send'),
          ),
        ],
      ),
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({
    required this.label,
    required this.accounts,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<Account> accounts;
  final Account? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value?.id,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final a in accounts)
          DropdownMenuItem(
              value: a.id, child: Text('${a.name} · ${a.balance}')),
      ],
      onChanged: onChanged,
    );
  }
}
