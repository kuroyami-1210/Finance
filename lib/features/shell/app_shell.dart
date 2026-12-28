import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../home/home_page.dart';
import '../recap/recap_page.dart';
import '../settings/settings_page.dart';
import '../transactions/history_page.dart';
import '../transactions/transaction_form_page.dart';

/// Kerangka utama dengan navigasi bawah empat menu.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _pages = <Widget>[
    HomePage(),
    HistoryPage(),
    RecapPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: _pages),
      floatingActionButton: selectedTab == 0
          ? FloatingActionButton.extended(
              key: const ValueKey('home-add-transaction'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TransactionFormPage(),
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catat'),
            )
          : null,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (index) =>
              ref.read(selectedTabProvider.notifier).select(index),
          destinations: const [
            NavigationDestination(
              key: ValueKey('nav-home'),
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              key: ValueKey('nav-history'),
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Riwayat',
            ),
            NavigationDestination(
              key: ValueKey('nav-recap'),
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Rekap',
            ),
            NavigationDestination(
              key: ValueKey('nav-settings'),
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}
