
import 'package:flutter/material.dart';

import 'pages/dashboard_page.dart';
import 'pages/riwayat_page.dart';
import 'pages/laporan_page.dart';
import 'pages/akun_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() =>
      _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int selectedIndex = 0;

  final ValueNotifier<int> tabAktif = ValueNotifier<int>(0);

  final List<GlobalKey<NavigatorState>> navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  void pindahTab(int index) {
    setState(() {
      selectedIndex = index;
    });

    tabAktif.value = index;
  }

  Widget buildTab(int index, Widget page) {
    return Navigator(
      key: navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => page,
        );
      },
    );
  }

  @override
  void dispose() {
    tabAktif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          buildTab(
            0,
            DashboardPage(
              onOpenLaporan: () {
                pindahTab(2);
              },
              onOpenTransaksi: () {
                pindahTab(1);
              },
            ),
          ),
          buildTab(
            1,
            RiwayatPage(tabAktif: tabAktif),
          ),
          buildTab(2, const LaporanPage()),
          buildTab(3, const AkunPage()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: selectedIndex,
        indicatorColor: const Color(0xFFDDF5F2),
        onDestinationSelected: pindahTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
