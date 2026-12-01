import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/bank_card.dart';

String statusLabel(AppLocalizations l10n, CardStatus status) =>
    switch (status) {
      CardStatus.active => l10n.statusActive,
      CardStatus.frozen => l10n.statusFrozen,
      CardStatus.blocked => l10n.statusBlocked,
    };

/// Card artwork placeholder. shortcut: gradient by card type, replace with
/// bank-provided product artwork.
class CardFace extends StatelessWidget {
  const CardFace({super.key, required this.card, this.onTap, this.pan});

  final BankCard card;
  final VoidCallback? onTap;

  /// Full PAN while revealed; masked PAN otherwise.
  final String? pan;

  @override
  Widget build(BuildContext context) {
    final colors = switch (card.type) {
      CardType.debit => const [Color(0xFF1A237E), Color(0xFF3949AB)],
      CardType.credit => const [Color(0xFF4E342E), Color(0xFFB8860B)],
      CardType.prepaid => const [Color(0xFF004D40), Color(0xFF26A69A)],
    };
    final inactive = card.status != CardStatus.active;

    return Semantics(
      button: onTap != null,
      label: '${card.productName}, ${card.last4}, '
          '${statusLabel(context.l10n, card.status)}',
      child: AspectRatio(
        aspectRatio: 1.586, // ISO/IEC 7810 ID-1
        child: Material(
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
            ),
            child: InkWell(
              onTap: onTap,
              child: Opacity(
                opacity: inactive ? 0.6 : 1,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: DefaultTextStyle(
                    style: const TextStyle(color: Colors.white),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                card.productName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (inactive)
                              Chip(
                                avatar: Icon(
                                  card.status == CardStatus.frozen
                                      ? Icons.ac_unit
                                      : Icons.block,
                                  size: 16,
                                ),
                                label: Text(
                                    statusLabel(context.l10n, card.status)),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                        const Spacer(),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            pan ?? card.maskedPan,
                            style: const TextStyle(
                              fontSize: 22,
                              letterSpacing: 2,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
