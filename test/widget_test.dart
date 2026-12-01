import 'package:banking_poc/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, {String? language}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      overrides: await testOverrides(
        prefs: {if (language != null) 'settings.locale': language},
      ),
      child: const BankingApp(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> enterPin(WidgetTester tester, String pin) async {
    for (final d in pin.split('')) {
      await tester.tap(find.byKey(Key('pin_$d')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('PIN setup leads to accounts', (tester) async {
    await pumpApp(tester);

    expect(find.text('Create your 4-digit PIN'), findsOneWidget);
    await enterPin(tester, '2580');
    expect(find.text('Confirm your PIN'), findsOneWidget);
    await enterPin(tester, '2580');

    expect(find.text('Current account'), findsOneWidget);
    expect(find.text('2500.00 TND'), findsOneWidget);
  });

  testWidgets('mismatched confirmation restarts setup', (tester) async {
    await pumpApp(tester);
    await enterPin(tester, '2580');
    await enterPin(tester, '1111');

    expect(find.text('PINs do not match. Try again.'), findsOneWidget);
    expect(find.text('Create your 4-digit PIN'), findsOneWidget);
  });

  testWidgets('card details are masked until verified', (tester) async {
    await pumpApp(tester);
    await enterPin(tester, '2580');
    await enterPin(tester, '2580');

    await tester.tap(find.text('Cards').last);
    await tester.pumpAndSettle();
    expect(find.text('**** **** **** 4821'), findsOneWidget);

    await tester.tap(find.text('Visa Classic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show card details'));
    await tester.pumpAndSettle();

    expect(find.text('5300 1200 3400 4821'), findsWidgets);

    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();
    expect(find.text('5300 1200 3400 4821'), findsNothing);
  });

  testWidgets('French language setting renders French UI', (tester) async {
    await pumpApp(tester, language: 'fr');

    expect(find.text('Créez votre code PIN à 4 chiffres'), findsOneWidget);
    await enterPin(tester, '2580');
    await enterPin(tester, '2580');
    expect(find.text('Comptes'), findsWidgets);
    expect(find.text('Cartes'), findsOneWidget);
  });
}
