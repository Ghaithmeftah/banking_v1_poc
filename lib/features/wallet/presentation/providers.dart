import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/in_memory_wallet_repository.dart';
import '../domain/transfer_funds.dart';
import '../domain/wallet_repository.dart';

/// Composition root for the feature. Tests override [walletRepositoryProvider].
final walletRepositoryProvider =
    Provider<WalletRepository>((ref) => InMemoryWalletRepository());

final transferFundsProvider = Provider<TransferFunds>(
    (ref) => TransferFunds(ref.watch(walletRepositoryProvider)));
