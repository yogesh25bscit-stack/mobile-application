import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'checklist_screen.dart';
import 'dashboard_screen.dart';
import 'learn_screen.dart';
import 'saved_checklists_screen.dart';

/// Root scaffold with 4-tab Material 3 bottom navigation and centered max width.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _goToTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  String get _appBarTitle {
    switch (_currentIndex) {
      case 0:
        return 'Legal Awareness';
      case 1:
        return 'Learn';
      case 2:
        return 'Breach Checklist';
      case 3:
        return 'Saved Plans';
      default:
        return 'Legal Awareness';
    }
  }

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }

  String _themeTooltip(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Theme: Light (tap to switch)';
      case ThemeMode.dark:
        return 'Theme: Dark (tap to switch)';
      case ThemeMode.system:
        return 'Theme: System (tap to switch)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = widget.controller;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, _) {
        final List<Widget> pages = <Widget>[
          DashboardScreen(controller: c, onNavigateTab: _goToTab),
          const LearnScreen(),
          ChecklistScreen(
            controller: c,
            onOpenSavedTab: () => _goToTab(3),
          ),
          SavedChecklistsScreen(
            controller: c,
            onStartAssessment: () => _goToTab(2),
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    Icons.shield_rounded,
                    size: 19,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Text(_appBarTitle),
              ],
            ),
            actions: <Widget>[
              IconButton(
                icon: Icon(_themeIcon(c.themeMode)),
                tooltip: _themeTooltip(c.themeMode),
                onPressed: c.cycleThemeMode,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: IndexedStack(
                index: _currentIndex,
                children: pages,
              ),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _goToTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Learn',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Checklist',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_border_rounded),
                selectedIcon: Icon(Icons.bookmark_rounded),
                label: 'Saved',
              ),
            ],
          ),
        );
      },
    );
  }
}
