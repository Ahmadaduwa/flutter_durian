import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'home_screen.dart'; // This becomes the "Scan" tab
import 'history_screen.dart';
import 'encyclopedia_screen.dart';
import 'settings_screen.dart';
import 'dashboard_screen.dart';
import '../utils/app_localizations.dart';

class MainScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  const MainScreen({super.key, required this.cameras});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    // Create pages here to pass current index state
    final pages = [
      const DashboardScreen(),
      HomeScreen(
        cameras: widget.cameras,
        isActive: _currentIndex == 1, // Activate only when selected
      ),
      const HistoryScreen(),
      const EncyclopediaScreen(),
      const SettingsScreen(),
    ];

    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: Colors.white,
            elevation: 3,
            indicatorColor: Colors.greenAccent.withValues(alpha: 0.5),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard),
                label: AppLocalizations.get('dashboard'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.camera_alt_outlined),
                selectedIcon: const Icon(Icons.camera_alt),
                label: AppLocalizations.get('scan'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.history_outlined),
                selectedIcon: const Icon(Icons.history),
                label: AppLocalizations.get('history'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: AppLocalizations.get('learn'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: AppLocalizations.get('settings'),
              ),
            ],
          ),
        );
      },
    );
  }
}
