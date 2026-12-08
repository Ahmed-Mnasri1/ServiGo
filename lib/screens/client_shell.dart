import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import 'home_tab.dart';
import 'results_screen.dart';
import 'profile_tab.dart';

/// The client app: 4 · Accueil, search and profile, in a bottom bar.
class ClientShell extends StatefulWidget {
  const ClientShell({super.key});

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeTab(),
          ResultsScreen(embedded: true),
          ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            key: const Key('nav-home'),
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: context.t('nav_home'),
          ),
          NavigationDestination(
            key: const Key('nav-search'),
            icon: const Icon(Icons.search_rounded),
            selectedIcon: const Icon(Icons.search_rounded),
            label: context.t('nav_search'),
          ),
          NavigationDestination(
            key: const Key('nav-profile'),
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: context.t('nav_profile'),
          ),
        ],
      ),
    );
  }
}
