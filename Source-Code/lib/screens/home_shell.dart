import 'package:flutter/material.dart';

import '../data/app_strings.dart';
import '../state/app_controller.dart';
import '../widgets/app_logo.dart';
import 'cases_screen.dart';
import 'checklist_screen.dart';
import 'dashboard_screen.dart';
import 'learn_screen.dart';
import 'me_screen.dart';

/// Root scaffold with 4-tab Material 3 bottom navigation:
/// 1. Home  2. My Cases  3. Learn  4. Me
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

  void _openAssessment() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext ctx) => Scaffold(
          appBar: AppBar(title: const Text('Readiness Check')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: ChecklistScreen(
                controller: widget.controller,
                onOpenSavedTab: () {
                  Navigator.of(ctx).pop();
                  _goToTab(1);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _appBarTitle {
    final lang = widget.controller.profile.language;
    switch (_currentIndex) {
      case 0:
        return AppStrings.t('appName', lang);
      case 1:
        return AppStrings.t('tabCases', lang);
      case 2:
        return AppStrings.t('tabLearn', lang);
      case 3:
        return AppStrings.t('tabMe', lang);
      default:
        return AppStrings.t('appName', lang);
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
    final lang = c.profile.language;

    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, _) {
        final List<Widget> pages = <Widget>[
          DashboardScreen(
            controller: c,
            onNavigateTab: (int idx) {
              // Map old DashboardScreen calls gracefully during Phase 1:
              // 1 -> Learn (now index 2), 2 -> Assessment (push), 3 -> Cases (now index 1)
              if (idx == 1) {
                _goToTab(2);
              } else if (idx == 2) {
                _openAssessment();
              } else if (idx == 3) {
                _goToTab(1);
              } else {
                _goToTab(idx);
              }
            },
          ),
          CasesScreen(
            controller: c,
            onStartAssessment: _openAssessment,
          ),
          const LearnScreen(),
          MeScreen(controller: c),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AppLogo(size: 32),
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
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: AppStrings.t('tabHome', lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.folder_outlined),
                selectedIcon: const Icon(Icons.folder_rounded),
                label: AppStrings.t('tabCases', lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: AppStrings.t('tabLearn', lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: AppStrings.t('tabMe', lang),
              ),
            ],
          ),
        );
      },
    );
  }
}
