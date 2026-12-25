import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/home/home_screen.dart';
import '../features/logs/logs_screen.dart';
import '../features/people/people_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/settings/settings_sheet.dart';
import '../features/sites/sites_screen.dart';
import '../state/plan_scope.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.initialIndex = 0,
    this.openSettingsOnStart = false,
  });

  final int initialIndex;
  final bool openSettingsOnStart;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 4);
    if (widget.openSettingsOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openSettings(context);
      });
    }
  }

  void _openSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  static const List<String> _titles = [
    'PickupSafe',
    'People & Codes',
    'Incident Plan',
    'Pickup Sites',
    'Handoff Logs',
  ];

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final isIncident = controller.state.incidentModeActive;
    final colors = context.pickupColors;
    final brightness = Theme.of(context).brightness;

    final screens = [
      HomeScreen(onNavigateToTab: _goToTab),
      const PeopleScreen(),
      const PlanScreen(),
      const SitesScreen(),
      const LogsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              isIncident ? Icons.warning_amber_rounded : Icons.shield,
              color: isIncident
                  ? colors.urgent
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Text(
              _titles[_selectedIndex],
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: brightness == Brightness.dark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: () {
              controller.setThemeMode(
                brightness == Brightness.dark
                    ? ThemeMode.light
                    : ThemeMode.dark,
              );
            },
            icon: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Settings & export',
            onPressed: () => _openSettings(context),
            icon: const Icon(Icons.tune_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'People',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Sites',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Logs',
          ),
        ],
      ),
    );
  }
}
