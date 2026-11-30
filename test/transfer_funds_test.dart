import 'package:fintech_wallet/core/money.dart';
import 'package:fintech_wallet/features/wallet/data/in_memory_wallet_repository.dart';
import 'package:fintech_wallet/features/wallet/domain/account.dart';
import 'package:fintech_wallet/features/wallet/domain/transfer_funds.dart';
import 'package:fintech_wallet/features/wallet/domain/wallet_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const main = Account(id: 'a', name: 'Main', balance: Money(1000, 'TND'));
  const savings = Account(id: 'b', name: 'Savings', balance: Money(0, 'TND'));
  const euro = Account(id: 'c', name: 'Euro', balance: Money(0, 'EUR'));

  late InMemoryWalletRepository repo;
  late TransferFunds transfer;

  setUp(() {
    repo = InMemoryWalletRepository(
        seed: [main, savings, euro], latency: Duration.zero);
    transfer = TransferFunds(repo);
  });

  test('moves money atomically between accounts', () async {
    await transfer(
        from: main,
        to: savings,
        amount: const Money(400, 'TND'),
        idempotencyKey: 'k1');

    final accounts = {
      for (final a in await repo.getAccounts()) a.id: a.balance
    };
    expect(accounts['a'], const Money(600, 'TND'));
    expect(accounts['b'], const Money(400, 'TND'));
    expect(await repo.getTransactions(), hasLength(1));
  });

  test('same idempotency key never moves money twice', () async {
    const amount = Money(400, 'TND');
    final first = await transfer(
        from: main, to: savings, amount: amount, idempotencyKey: 'k1');
    final retry = await transfer(
        from: main, to: savings, amount: amount, idempotencyKey: 'k1');

    expect(retry.id, first.id);
    final accounts = {
      for (final a in await repo.getAccounts()) a.id: a.balance
    };
    expect(accounts['a'], const Money(600, 'TND'));
  });

  group('validation', () {
    final cases = <String, (Account, Account, Money, Type)>{
      'zero amount': (main, savings, const Money(0, 'TND'), InvalidAmount),
      'over balance': (
        main,
        savings,
        const Money(1001, 'TND'),
        InsufficientFunds
      ),
      'same account': (main, main, const Money(1, 'TND'), SameAccount),
      'currency mismatch': (
        main,
        euro,
        const Money(1, 'TND'),
        CurrencyMismatch
      ),
    };

    cases.forEach((name, c) {
      test('rejects $name without touching the repository', () async {
        final (from, to, amount, failure) = c;
        await expectLater(
          transfer(from: from, to: to, amount: amount, idempotencyKey: name),
          throwsA(isA<WalletFailure>()
              .having((f) => f.runtimeType, 'type', failure)),
        );
        expect(await repo.getTransactions(), isEmpty);
      });
    });
  });

  test('repository re-checks balance even if client data is stale', () async {
    const stale = Account(id: 'a', name: 'Main', balance: Money(999999, 'TND'));
    await expectLater(
      transfer(
          from: stale,
          to: savings,
          amount: const Money(5000, 'TND'),
          idempotencyKey: 'k'),
      throwsA(isA<InsufficientFunds>()),
    );
  });
}
