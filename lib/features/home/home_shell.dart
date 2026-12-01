import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../accounts/presentation/accounts_screen.dart';
import '../cards/presentation/cards_screen.dart';
import '../settings/settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // IndexedStack keeps each tab's scroll position and nested state.
      body: IndexedStack(
        index: _index,
        children: const [AccountsScreen(), CardsScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.account_balance_outlined),
            label: l10n.navAccounts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.credit_card),
            label: l10n.navCards,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
