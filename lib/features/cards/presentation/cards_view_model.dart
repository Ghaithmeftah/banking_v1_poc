import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/in_memory_card_repository.dart';
import '../domain/bank_card.dart';
import '../domain/card_repository.dart';

final cardRepositoryProvider =
    Provider<CardRepository>((ref) => InMemoryCardRepository());

/// null = show all cards.
final cardStatusFilterProvider = StateProvider<CardStatus?>((ref) => null);

/// ViewModel for the card list and card actions.
class CardsViewModel extends AsyncNotifier<List<BankCard>> {
  final Set<String> _inFlight = {};

  @override
  Future<List<BankCard>> build() => ref.read(cardRepositoryProvider).getCards();

  bool isBusy(String cardId) => _inFlight.contains(cardId);

  Future<void> refresh() async {
    state = const AsyncLoading<List<BankCard>>().copyWithPrevious(state);
    state = await AsyncValue.guard(ref.read(cardRepositoryProvider).getCards);
  }

  Future<void> freeze(String cardId) =>
      _act(cardId, ref.read(cardRepositoryProvider).freeze);

  Future<void> unfreeze(String cardId) =>
      _act(cardId, ref.read(cardRepositoryProvider).unfreeze);

  /// Runs a card action once per card at a time (duplicate-submit guard)
  /// and replaces only that card in the list. Errors are rethrown so the
  /// View can show them without losing the list.
  Future<void> _act(
    String cardId,
    Future<BankCard> Function(String) action,
  ) async {
    if (!_inFlight.add(cardId)) return;
    ref.notifyListeners();
    try {
      final updated = await action(cardId);
      final cards = state.valueOrNull ?? const <BankCard>[];
      state = AsyncData([
        for (final c in cards) c.id == updated.id ? updated : c,
      ]);
    } finally {
      _inFlight.remove(cardId);
      ref.notifyListeners();
    }
  }
}

final cardsViewModelProvider =
    AsyncNotifierProvider<CardsViewModel, List<BankCard>>(CardsViewModel.new);

/// Cards after applying the status filter; derived, never stored twice.
final filteredCardsProvider = Provider<AsyncValue<List<BankCard>>>((ref) {
  final filter = ref.watch(cardStatusFilterProvider);
  return ref.watch(cardsViewModelProvider).whenData(
        (cards) => filter == null
            ? cards
            : cards.where((c) => c.status == filter).toList(),
      );
});
