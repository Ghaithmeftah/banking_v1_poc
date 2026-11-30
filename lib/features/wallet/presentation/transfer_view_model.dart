import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money.dart';
import '../domain/account.dart';
import '../domain/wallet_failure.dart';
import 'providers.dart';
import 'wallet_view_model.dart';

/// ViewModel for the transfer form. State is the submission status;
/// AsyncData(true) means the transfer succeeded.
class TransferViewModel extends AutoDisposeNotifier<AsyncValue<bool>> {
  // One key per form session: retries after a timeout reuse it, so the
  // backend can de-duplicate and money never moves twice.
  late final String _idempotencyKey =
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

  @override
  AsyncValue<bool> build() => const AsyncData(false);

  Future<void> submit({
    required Account from,
    required Account to,
    required String rawAmount,
    String? note,
  }) async {
    if (state.isLoading) return; // guard against double taps
    final amount = Money.tryParse(rawAmount, from.balance.currency);
    if (amount == null) {
      state = AsyncError(const InvalidAmount(), StackTrace.current);
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(transferFundsProvider).call(
            from: from,
            to: to,
            amount: amount,
            idempotencyKey: _idempotencyKey,
            note: note,
          );
      await ref.read(walletViewModelProvider.notifier).refresh();
      return true;
    });
  }
}

final transferViewModelProvider =
    NotifierProvider.autoDispose<TransferViewModel, AsyncValue<bool>>(
        TransferViewModel.new);
