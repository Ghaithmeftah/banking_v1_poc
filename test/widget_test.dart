import 'package:fintech_wallet/features/wallet/data/in_memory_wallet_repository.dart';
import 'package:fintech_wallet/features/wallet/presentation/providers.dart';
import 'package:fintech_wallet/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        walletRepositoryProvider.overrideWithValue(
          InMemoryWalletRepository(latency: Duration.zero),
        ),
      ],
      child: const WalletApp(),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('dashboard shows account balances', (tester) async {
    await pumpApp(tester);

    expect(find.text('Main account'), findsOneWidget);
    expect(find.text('2500.00 TND'), findsOneWidget);
    expect(find.text('No transactions yet.'), findsOneWidget);
  });

  testWidgets('transfer updates balances and history', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amountField')), '25');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Transfer completed'), findsOneWidget);
    expect(find.text('2475.00 TND'), findsOneWidget);
    expect(find.text('No transactions yet.'), findsNothing);
  });

  testWidgets('insufficient funds shows an error and stays on the form',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amountField')), '999999');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Insufficient funds.'), findsOneWidget);
    expect(find.text('Send'), findsOneWidget);
  });
}
