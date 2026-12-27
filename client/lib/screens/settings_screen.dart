import 'package:flutter/material.dart';
import '../lino_strings.dart';
import '../services/platform_bridge.dart';
import '../theme/lino_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.palette,
    required this.onAppearanceChanged,
    required this.onLanguageChanged,
  });

  final ThemeMode themeMode;
  final int palette;
  final void Function(ThemeMode, int) onAppearanceChanged;
  final ValueChanged<Locale> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final strings = LinoStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(strings.settings, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(strings.settingsDescription, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 22),
        Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(strings.language, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(strings.persian)),
                ButtonSegment(value: true, label: Text(strings.english)),
              ],
              selected: {strings.isEnglish},
              onSelectionChanged: (value) => onLanguageChanged(
                value.first ? const Locale('en') : const Locale('fa'),
              ),
            ),
            const SizedBox(height: 24),
            Text(strings.displayMode, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_rounded), label: Text(strings.light)),
                ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_rounded), label: Text(strings.dark)),
                ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.settings_suggest_rounded), label: Text(strings.system)),
              ],
              selected: {themeMode},
              onSelectionChanged: (value) => onAppearanceChanged(value.first, palette),
            ),
            const SizedBox(height: 24),
            Text(strings.colorPalette, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Wrap(spacing: 12, runSpacing: 12, children: [
              for (var i = 0; i < LinoTheme.palettes.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => onAppearanceChanged(themeMode, i),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: LinoTheme.palettes[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette == i ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: palette == i ? const Icon(Icons.check_rounded, color: Colors.black, size: 19) : null,
                  ),
                ),
            ]),
          ]),
        )),
        const SizedBox(height: 14),
        Card(child: ListTile(
          leading: const Icon(Icons.settings_applications_rounded),
          title: Text(strings.upstreamSettings),
          subtitle: Text(strings.advancedSubtitle),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: () async {
            final result = await PlatformBridge.openNativeApp();
            if (!context.mounted) return;
            if (result['ok'] != true) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.nativeSettingsFailed)),
              );
            }
          },
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.memory_rounded),
          title: Text(strings.engine),
          subtitle: Text(strings.engineDescription),
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.info_outline_rounded),
          title: Text(strings.appVersion),
          subtitle: Text(strings.appVersionDescription),
        )),
      ],
    );
  }
}
