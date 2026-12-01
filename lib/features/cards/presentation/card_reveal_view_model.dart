import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_auth.dart';
import '../domain/bank_card.dart';
import '../domain/card_failure.dart';
import 'cards_view_model.dart';

/// How long revealed card data stays on screen.
final revealDurationProvider =
    Provider<Duration>((ref) => const Duration(seconds: 30));

/// ViewModel for revealing PAN/CVV of one card.
///
/// Security rules enforced here, not in the widget:
/// - biometric/device verification before every reveal;
/// - secrets held in memory only, never persisted or logged;
/// - auto-hidden after [revealDurationProvider], when the app is hidden,
///   and when the screen is disposed.
class CardRevealViewModel
    extends AutoDisposeFamilyNotifier<AsyncValue<CardSecrets?>, String> {
  Timer? _hideTimer;

  @override
  AsyncValue<CardSecrets?> build(String cardId) {
    final lifecycle = AppLifecycleListener(onHide: hide);
    ref.onDispose(() {
      _hideTimer?.cancel();
      lifecycle.dispose();
    });
    return const AsyncData(null);
  }

  Future<void> reveal(String reason) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final verified =
          await ref.read(biometricAuthProvider).authenticate(reason);
      if (!verified) throw const AuthenticationRequired();
      return ref.read(cardRepositoryProvider).revealSecrets(arg);
    });
    if (state.valueOrNull != null) {
      _hideTimer?.cancel();
      _hideTimer = Timer(ref.read(revealDurationProvider), hide);
    }
  }

  void hide() {
    _hideTimer?.cancel();
    state = const AsyncData(null);
  }
}

final cardRevealViewModelProvider = NotifierProvider.autoDispose
    .family<CardRevealViewModel, AsyncValue<CardSecrets?>, String>(
  CardRevealViewModel.new,
);
