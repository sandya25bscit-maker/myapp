import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/offline_status_badge.dart';
import '../features/incident/respond_screen.dart';
import '../features/kit/kit_screen.dart';
import '../features/people/people_screen.dart';
import '../features/plan/plan_hub_screen.dart';
import '../features/settings/settings_sheet.dart';
import '../state/auth_scope.dart';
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
    _selectedIndex = widget.initialIndex.clamp(0, 3);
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
    'PickupSafe · Plan',
    'PickupSafe · Respond',
    'PickupSafe · Circle',
    'PickupSafe · Kit',
  ];

  void _goToTab(int index) {
    setState(() => _selectedIndex = index.clamp(0, 3));
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final auth = AuthScope.maybeOf(context);
    final currentUser = auth?.currentUser;
    final isIncident = controller.state.incidentModeActive;
    final colors = context.pickupColors;
    final brightness = Theme.of(context).brightness;
    final strings = AppStrings(
      controller.state.appLanguage,
      plainLanguage: controller.state.plainLanguageMode,
    );

    final screens = [
      PlanHubScreen(onNavigateToTab: _goToTab),
      RespondScreen(onNavigateToTab: _goToTab),
      const PeopleScreen(),
      const KitScreen(),
    ];

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
              Flexible(
                child: Text(
                  _titles[_selectedIndex],
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          actions: [
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: OfflineStatusBadge(compact: true),
            ),
            if (currentUser != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Chip(
                  label: Text(
                    currentUser.role.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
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
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.assignment_outlined),
              selectedIcon: const Icon(Icons.assignment),
              label: strings.tabPlan,
            ),
            NavigationDestination(
              icon: const Icon(Icons.emergency_outlined),
              selectedIcon: const Icon(Icons.emergency),
              label: strings.tabRespond,
            ),
            NavigationDestination(
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups),
              label: strings.tabCircle,
            ),
            NavigationDestination(
              icon: const Icon(Icons.medical_services_outlined),
              selectedIcon: const Icon(Icons.medical_services),
              label: strings.tabKit,
            ),
          ],
        ),
      ),
    );
  }
}
