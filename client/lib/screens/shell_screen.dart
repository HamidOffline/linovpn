import 'package:flutter/material_ui.dart';
import '../services/platform_bridge.dart';
import 'home_screen.dart';
import 'servers_screen.dart';
import 'subscriptions_screen.dart';
import 'settings_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({
    super.key,
    required this.themeMode,
    required this.palette,
    required this.onAppearanceChanged,
  });

  final ThemeMode themeMode;
  final int palette;
  final void Function(ThemeMode, int) onAppearanceChanged;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  bool _busy = false;

  Future<void> _connectionAction(bool connect) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = connect
        ? await PlatformBridge.connect()
        : await PlatformBridge.disconnect();
    if (!mounted) return;
    setState(() => _busy = false);
    final ok = result['ok'] == true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (connect ? 'درخواست اتصال ارسال شد' : 'درخواست قطع اتصال ارسال شد')
            : 'موتور بومی هنوز به رابط Flutter متصل نشده است؛ اتصال واقعی فعال نیست.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onConnect: () => _connectionAction(true)),
      const ServersScreen(),
      const SubscriptionsScreen(),
      SettingsScreen(
        themeMode: widget.themeMode,
        palette: widget.palette,
        onAppearanceChanged: widget.onAppearanceChanged,
      ),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              if (MediaQuery.sizeOf(context).width >= 900)
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (value) => setState(() => _index = value),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('خانه')),
                    NavigationRailDestination(icon: Icon(Icons.dns_rounded), label: Text('سرورها')),
                    NavigationRailDestination(icon: Icon(Icons.link_rounded), label: Text('اشتراک‌ها')),
                    NavigationRailDestination(icon: Icon(Icons.tune_rounded), label: Text('تنظیمات')),
                  ],
                ),
              Expanded(
                child: IndexedStack(index: _index, children: pages),
              ),
            ],
          ),
        ),
        bottomNavigationBar: MediaQuery.sizeOf(context).width < 900
            ? NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (value) => setState(() => _index = value),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'خانه'),
                  NavigationDestination(icon: Icon(Icons.dns_rounded), label: 'سرورها'),
                  NavigationDestination(icon: Icon(Icons.link_rounded), label: 'اشتراک'),
                  NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'تنظیمات'),
                ],
              )
            : null,
      ),
    );
  }
}
