import 'package:banking_poc/features/cards/data/in_memory_card_repository.dart';
import 'package:banking_poc/features/cards/domain/bank_card.dart';
import 'package:banking_poc/features/cards/domain/card_failure.dart';
import 'package:banking_poc/features/cards/presentation/card_reveal_view_model.dart';
import 'package:banking_poc/features/cards/presentation/cards_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// Counts calls so the duplicate-submit guard can be asserted.
class CountingCardRepository extends InMemoryCardRepository {
  CountingCardRepository() : super(latency: const Duration(milliseconds: 20));
  int freezeCalls = 0;

  @override
  Future<BankCard> freeze(String cardId) {
    freezeCalls++;
    return super.freeze(cardId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InMemoryCardRepository state rules', () {
    final repo = InMemoryCardRepository(latency: Duration.zero);

    test('freeze active card, then freezing again is idempotent', () async {
      expect((await repo.freeze('card_1')).status, CardStatus.frozen);
      expect((await repo.freeze('card_1')).status, CardStatus.frozen);
      expect((await repo.unfreeze('card_1')).status, CardStatus.active);
    });

    test('blocked card cannot be frozen, unfrozen or revealed', () async {
      await expectLater(
          repo.freeze('card_3'), throwsA(isA<InvalidCardState>()));
      await expectLater(
          repo.unfreeze('card_3'), throwsA(isA<InvalidCardState>()));
      await expectLater(
          repo.revealSecrets('card_3'), throwsA(isA<InvalidCardState>()));
    });

    test('unknown card', () async {
      await expectLater(repo.freeze('nope'), throwsA(isA<CardNotFound>()));
    });
  });

  group('CardsViewModel', () {
    late ProviderContainer container;
    late CountingCardRepository repo;

    setUp(() async {
      repo = CountingCardRepository();
      container = ProviderContainer(overrides: [
        ...await testOverrides(),
        cardRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);
      await container.read(cardsViewModelProvider.future);
    });

    test('double tap sends a single freeze request', () async {
      final vm = container.read(cardsViewModelProvider.notifier);
      await Future.wait([vm.freeze('card_1'), vm.freeze('card_1')]);

      expect(repo.freezeCalls, 1);
      final card = container
          .read(cardsViewModelProvider)
          .requireValue
          .firstWhere((c) => c.id == 'card_1');
      expect(card.status, CardStatus.frozen);
      expect(vm.isBusy('card_1'), isFalse);
    });

    test('status filter narrows the list', () {
      container.read(cardStatusFilterProvider.notifier).state =
          CardStatus.frozen;
      final cards = container.read(filteredCardsProvider).requireValue;
      expect(cards.map((c) => c.id), ['card_2']);
    });
  });

  group('CardRevealViewModel', () {
    late ProviderContainer container;
    late FakeBiometricAuth biometrics;

    setUp(() async {
      biometrics = FakeBiometricAuth();
      container = ProviderContainer(overrides: [
        ...await testOverrides(biometrics: biometrics),
        revealDurationProvider
            .overrideWithValue(const Duration(milliseconds: 50)),
      ]);
      addTearDown(container.dispose);
      container.listen(cardRevealViewModelProvider('card_1'), (_, __) {});
    });

    test('failed biometrics never fetches secrets', () async {
      biometrics.result = false;
      await container
          .read(cardRevealViewModelProvider('card_1').notifier)
          .reveal('why');

      final state = container.read(cardRevealViewModelProvider('card_1'));
      expect(state.error, isA<AuthenticationRequired>());
      expect(state.valueOrNull, isNull);
    });

    test('secrets are shown after verification and auto-hidden', () async {
      await container
          .read(cardRevealViewModelProvider('card_1').notifier)
          .reveal('why');
      final secrets =
          container.read(cardRevealViewModelProvider('card_1')).requireValue;
      expect(secrets!.pan, endsWith('4821'));
      expect(biometrics.calls, 1);

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(container.read(cardRevealViewModelProvider('card_1')).valueOrNull,
          isNull);
    });

    test('secrets never appear in toString', () {
      const s =
          CardSecrets(pan: '5300120034004821', cvv: '987', expiry: '1/30');
      expect(s.toString(), isNot(contains('4821')));
      expect(s.toString(), isNot(contains('987')));
    });
  });
}
