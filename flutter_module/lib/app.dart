import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  Locale _locale = const Locale('fa');

  @override
  void initState() {
    super.initState();
    unawaited(_loadPreferences());
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final modeIndex = preferences.getInt('lino.themeMode');
      final modes = ThemeMode.values;
      final language = preferences.getString('lino.language') ?? 'fa';
      if (!mounted) return;
      setState(() {
        _mode = modeIndex != null && modeIndex >= 0 && modeIndex < modes.length
            ? modes[modeIndex]
            : ThemeMode.dark;
        _palette = (preferences.getInt('lino.palette') ?? 0)
            .clamp(0, LinoTheme.palettes.length - 1).toInt();
        _locale = language == 'en' ? const Locale('en') : const Locale('fa');
      });
    } catch (_) {
      // Keep safe Persian/dark defaults when local preferences are unavailable.
    }
  }

  void _changeAppearance(ThemeMode mode, int palette) {
    setState(() {
      _mode = mode;
      _palette = palette.clamp(0, LinoTheme.palettes.length - 1).toInt();
    });
    unawaited(SharedPreferences.getInstance().then((preferences) async {
      await preferences.setInt('lino.themeMode', mode.index);
      await preferences.setInt('lino.palette', _palette);
    }));
  }

  void _changeLanguage(Locale locale) {
    final language = locale.languageCode == 'en' ? 'en' : 'fa';
    setState(() => _locale = Locale(language));
    unawaited(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('lino.language', language);
    }());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LinoVPN',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: LinoTheme.light(_palette),
      darkTheme: LinoTheme.dark(_palette),
      themeMode: _mode,
      home: ShellScreen(
        themeMode: _mode,
        palette: _palette,
        onAppearanceChanged: _changeAppearance,
        onLanguageChanged: _changeLanguage,
      ),
    );
  }
}
