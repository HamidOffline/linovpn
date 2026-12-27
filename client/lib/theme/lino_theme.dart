import 'package:flutter/material.dart';

class LinoTheme {
  static const palettes = <Color>[
    Color(0xFFD8AE62),
    Color(0xFF5B8DEF),
    Color(0xFF61A889),
    Color(0xFFB07ACB),
    Color(0xFF9A9662),
    Color(0xFFDB8B62),
    Color(0xFF9BABC9),
  ];

  static ThemeData light(int index) => _build(index, Brightness.light);
  static ThemeData dark(int index) => _build(index, Brightness.dark);

  static ThemeData _build(int index, Brightness brightness) {
    final seed = palettes[index.clamp(0, palettes.length - 1)];
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      surface: brightness == Brightness.dark
          ? const Color(0xFF111722)
          : const Color(0xFFF6F7FA),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF0B1018)
          : const Color(0xFFF3F5F8),
      cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.dark
            ? const Color(0xFF141C28)
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark
            ? const Color(0xFF1A2432)
            : const Color(0xFFF0F2F6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF111722)
            : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: .16),
      ),
    );
  }
}
