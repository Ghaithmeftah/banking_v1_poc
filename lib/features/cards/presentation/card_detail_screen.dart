import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/bank_card.dart';
import 'card_reveal_view_model.dart';
import 'card_widgets.dart';
import 'cards_view_model.dart';

class CardDetailScreen extends ConsumerWidget {
  const CardDetailScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cards = ref.watch(cardsViewModelProvider);
    final card = cards.valueOrNull?.where((c) => c.id == cardId).firstOrNull;
    if (card == null) {
      return Scaffold(
          appBar: AppBar(), body: Center(child: Text(l10n.errorCardNotFound)));
    }

    final viewModel = ref.read(cardsViewModelProvider.notifier);
    final busy = viewModel.isBusy(card.id);
    final reveal = ref.watch(cardRevealViewModelProvider(card.id));
    final secrets = reveal.valueOrNull;

    Future<void> toggleFreeze(bool freeze) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        freeze
            ? await viewModel.freeze(card.id)
            : await viewModel.unfreeze(card.id);
        messenger.showSnackBar(
          SnackBar(content: Text(freeze ? l10n.cardFrozen : l10n.cardUnfrozen)),
        );
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errorText(e))));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(card.productName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardFace(card: card, pan: secrets?.pan),
          const SizedBox(height: 16),
          SwitchListTile(
            secondary: const Icon(Icons.ac_unit),
            title: Text(card.status == CardStatus.frozen
                ? l10n.unfreezeCard
                : l10n.freezeCard),
            subtitle: Text(statusLabel(l10n, card.status)),
            value: card.status == CardStatus.frozen,
            // Disabled while a request is in flight: no duplicate submits.
            onChanged:
                busy || card.status == CardStatus.blocked ? null : toggleFreeze,
          ),
          const Divider(),
          if (secrets == null)
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: Text(l10n.showCardDetails),
              subtitle: reveal.hasError
                  ? Text(
                      l10n.errorText(reveal.error),
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    )
                  : null,
              trailing: reveal.isLoading
                  ? const SizedBox.square(
                      dimension: 24, child: CircularProgressIndicator())
                  : null,
              enabled: card.status != CardStatus.blocked && !reveal.isLoading,
              onTap: () => ref
                  .read(cardRevealViewModelProvider(card.id).notifier)
                  .reveal(l10n.revealReason),
            )
          else ...[
            ListTile(
                title: Text(l10n.cardNumber),
                subtitle: SelectableText(secrets.pan)),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                      title: Text(l10n.expiry), subtitle: Text(secrets.expiry)),
                ),
                Expanded(
                  child: ListTile(
                      title: Text(l10n.cvv), subtitle: Text(secrets.cvv)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.autoHideNotice(ref.read(revealDurationProvider).inSeconds),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: ref
                    .read(cardRevealViewModelProvider(card.id).notifier)
                    .hide,
                icon: const Icon(Icons.visibility_off_outlined),
                label: Text(l10n.hideCardDetails),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
