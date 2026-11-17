import 'package:flutter/material.dart';
import 'screens/main_shell_screen.dart';
import 'theme/theme.dart';

void main() {
  runApp(const BatteryVaultApp());
}

class BatteryVaultApp extends StatelessWidget {
  final int initialIndex;

  const BatteryVaultApp({
    super.key,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Battery Vault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: MainShellScreen(initialIndex: initialIndex),
    );
  }
}
