import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'navigation/app_shell.dart';

class PickupSafeApp extends StatelessWidget {
  const PickupSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PickupSafe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
