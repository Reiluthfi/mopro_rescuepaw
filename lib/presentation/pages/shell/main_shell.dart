import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/controller/auth_controller.dart';
import '../../provider/controller/notification_controller.dart';
import '../../../domain/model/user_model.dart';
import '../home/home_screen.dart';
import '../report/arsip_laporan_page.dart';
import '../adoption/page_katalog_adopsi.dart';
import '../notification/page_notifikasi.dart';
import '../profile/profile_page.dart';
import '../auth/login_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;

    if (user == null) {
      return const LoginPage();
    }

    final unreadCount = context
        .watch<NotificationController>()
        .unreadCountForUser(user);

    // M1: Fitur & navigasi mengikuti peran akun
    final List<_NavTab> tabs = _buildTabsForRole(user.role, unreadCount);

    if (_selectedIndex >= tabs.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: tabs.map((t) => t.page).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: tabs.map((t) => t.destination).toList(),
      ),
    );
  }

  List<_NavTab> _buildTabsForRole(UserRole role, int unreadCount) {
    final notifIcon = Badge(
      isLabelVisible: unreadCount > 0,
      label: Text('$unreadCount'),
      child: const Icon(Icons.notifications_outlined),
    );
    final notifSelectedIcon = Badge(
      isLabelVisible: unreadCount > 0,
      label: Text('$unreadCount'),
      child: const Icon(Icons.notifications),
    );

    switch (role) {
      case UserRole.pelapor:
        return [
          const _NavTab(
            page: HomeScreen(),
            destination: NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
          ),
          const _NavTab(
            page: ArsipLaporanPage(),
            destination: NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Laporan Saya',
            ),
          ),
          _NavTab(
            page: PageNotifikasi(),
            destination: NavigationDestination(
              icon: notifIcon,
              selectedIcon: notifSelectedIcon,
              label: 'Notifikasi',
            ),
          ),
          const _NavTab(
            page: ProfilePage(),
            destination: NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ),
        ];

      case UserRole.relawan:
        return [
          const _NavTab(
            page: HomeScreen(),
            destination: NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Radar & Peta',
            ),
          ),
          const _NavTab(
            page: ArsipLaporanPage(),
            destination: NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'Daftar Laporan',
            ),
          ),
          _NavTab(
            page: PageKatalogAdopsi(),
            destination: const NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets),
              label: 'Kelola Adopsi',
            ),
          ),
          _NavTab(
            page: PageNotifikasi(),
            destination: NavigationDestination(
              icon: notifIcon,
              selectedIcon: notifSelectedIcon,
              label: 'Notifikasi',
            ),
          ),
          const _NavTab(
            page: ProfilePage(),
            destination: NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ),
        ];

      case UserRole.adopter:
        return [
          _NavTab(
            page: PageKatalogAdopsi(),
            destination: const NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets),
              label: 'Katalog Adopsi',
            ),
          ),
          _NavTab(
            page: PageNotifikasi(),
            destination: NavigationDestination(
              icon: notifIcon,
              selectedIcon: notifSelectedIcon,
              label: 'Notifikasi',
            ),
          ),
          const _NavTab(
            page: ProfilePage(),
            destination: NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ),
        ];
    }
  }
}

class _NavTab {
  final Widget page;
  final NavigationDestination destination;

  const _NavTab({required this.page, required this.destination});
}