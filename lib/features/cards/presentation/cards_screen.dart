import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/async_view.dart';
import '../../../l10n/l10n.dart';
import '../domain/bank_card.dart';
import 'card_detail_screen.dart';
import 'card_widgets.dart';
import 'cards_view_model.dart';

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(cardStatusFilterProvider);

    void setFilter(CardStatus? status) =>
        ref.read(cardStatusFilterProvider.notifier).state = status;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCards)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.filterAll),
                  selected: filter == null,
                  onSelected: (_) => setFilter(null),
                ),
                for (final status in CardStatus.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(statusLabel(l10n, status)),
                    selected: filter == status,
                    onSelected: (_) => setFilter(status),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: AsyncView(
              value: ref.watch(filteredCardsProvider),
              onRetry: () =>
                  ref.read(cardsViewModelProvider.notifier).refresh(),
              data: (cards) => cards.isEmpty
                  ? Center(child: Text(l10n.noCards))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: cards.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => CardFace(
                        card: cards[i],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CardDetailScreen(cardId: cards[i].id),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
