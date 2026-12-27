import 'package:flutter/material.dart';
import '../services/platform_bridge.dart';
import '../theme/lino_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.palette,
    required this.onAppearanceChanged,
  });
  final ThemeMode themeMode;
  final int palette;
  final void Function(ThemeMode, int) onAppearanceChanged;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const Text('تنظیمات', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('شخصی‌سازی و ابزارهای موتور بومی', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 22),
      Card(child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('حالت نمایش', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_rounded), label: Text('روشن')),
              ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_rounded), label: Text('تیره')),
              ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.settings_suggest_rounded), label: Text('سیستم')),
            ],
            selected: {themeMode},
            onSelectionChanged: (value) => onAppearanceChanged(value.first, palette),
          ),
          const SizedBox(height: 24),
          const Text('رنگ‌بندی', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Wrap(spacing: 12, runSpacing: 12, children: [
            for (var i = 0; i < LinoTheme.palettes.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => onAppearanceChanged(themeMode, i),
                child: Container(
                  width: 38, height: 38,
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
        title: const Text('تنظیمات کامل موتور upstream'),
        subtitle: const Text('پروتکل‌ها، مسیریابی، VPN، DNS و تنظیمات پیشرفته'),
        trailing: const Icon(Icons.open_in_new_rounded),
        onTap: () async {
          final result = await PlatformBridge.openNativeApp();
          if (!context.mounted) return;
          if (result['ok'] != true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('باز کردن تنظیمات موتور ممکن نشد.')),
            );
          }
        },
      )),
      const Card(child: ListTile(
        leading: Icon(Icons.memory_rounded),
        title: Text('موتور اتصال'),
        subtitle: Text('Xray / v2rayNG native runtime'),
      )),
      const Card(child: ListTile(
        leading: Icon(Icons.info_outline_rounded),
        title: Text('LinoVPN NextGen'),
        subtitle: Text('رابط Flutter یکپارچه با موتور native'),
      )),
    ],
  );
}
