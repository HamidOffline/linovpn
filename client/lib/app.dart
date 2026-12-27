import 'package:flutter/material_ui.dart';
import 'screens/shell_screen.dart';
import 'theme/lino_theme.dart';

class LinoVpnApp extends StatefulWidget {
  const LinoVpnApp({super.key});

  @override
  State<LinoVpnApp> createState() => _LinoVpnAppState();
}

class _LinoVpnAppState extends State<LinoVpnApp> {
  ThemeMode _mode = ThemeMode.dark;
  int _palette = 0;

  void _changeAppearance(ThemeMode mode, int palette) {
    setState(() {
      _mode = mode;
      _palette = palette;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LinoVPN',
      debugShowCheckedModeBanner: false,
      theme: LinoTheme.light(_palette),
      darkTheme: LinoTheme.dark(_palette),
      themeMode: _mode,
      home: ShellScreen(
        themeMode: _mode,
        palette: _palette,
        onAppearanceChanged: _changeAppearance,
      ),
    );
  }
}
