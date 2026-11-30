import 'package:fintech_wallet/core/money.dart';
import 'package:fintech_wallet/features/wallet/data/in_memory_wallet_repository.dart';
import 'package:fintech_wallet/features/wallet/domain/account.dart';
import 'package:fintech_wallet/features/wallet/domain/wallet_failure.dart';
import 'package:fintech_wallet/features/wallet/presentation/providers.dart';
import 'package:fintech_wallet/features/wallet/presentation/transfer_view_model.dart';
import 'package:fintech_wallet/features/wallet/presentation/wallet_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const main = Account(id: 'a', name: 'Main', balance: Money(1000, 'TND'));
  const savings = Account(id: 'b', name: 'Savings', balance: Money(0, 'TND'));

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(overrides: [
      walletRepositoryProvider.overrideWithValue(
        InMemoryWalletRepository(seed: [main, savings], latency: Duration.zero),
      ),
    ]);
    addTearDown(container.dispose);
    // Keep the autoDispose view model alive for the whole test.
    container.listen(transferViewModelProvider, (_, __) {});
  });

  test('WalletViewModel loads accounts', () async {
    final state = await container.read(walletViewModelProvider.future);
    expect(state.accounts.map((a) => a.id), ['a', 'b']);
  });

  test('successful transfer refreshes wallet balances', () async {
    await container.read(walletViewModelProvider.future);
    await container
        .read(transferViewModelProvider.notifier)
        .submit(from: main, to: savings, rawAmount: '2.50');

    expect(container.read(transferViewModelProvider).valueOrNull, isTrue);
    final wallet = container.read(walletViewModelProvider).requireValue;
    expect(wallet.accounts.first.balance, const Money(750, 'TND'));
    expect(wallet.transactions, hasLength(1));
  });

  test('unparsable amount surfaces InvalidAmount', () async {
    await container
        .read(transferViewModelProvider.notifier)
        .submit(from: main, to: savings, rawAmount: 'abc');

    expect(
        container.read(transferViewModelProvider).error, isA<InvalidAmount>());
  });

  test('insufficient funds surfaces typed failure', () async {
    await container
        .read(transferViewModelProvider.notifier)
        .submit(from: main, to: savings, rawAmount: '50');

    expect(container.read(transferViewModelProvider).error,
        isA<InsufficientFunds>());
  });
}
