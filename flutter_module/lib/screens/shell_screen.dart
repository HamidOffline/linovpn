import 'dart:async';
import 'package:flutter/material.dart';
import '../lino_strings.dart';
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
    required this.onLanguageChanged,
  });

  final ThemeMode themeMode;
  final int palette;
  final void Function(ThemeMode, int) onAppearanceChanged;
  final ValueChanged<Locale> onLanguageChanged;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  bool _busy = false;
  bool _connected = false;
  bool _testing = false;
  StreamSubscription<Map<String, Object?>>? _statusSubscription;
  String _selectedGuid = '';
  String _selectedName = '';
  List<Map<String, Object?>> _servers = [];
  List<Map<String, Object?>> _subscriptions = [];

  int get _selectedDelay {
    for (final server in _servers) {
      if (server['guid'] == _selectedGuid) {
        return (server['delay'] as num?)?.toInt() ?? 0;
      }
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    _refresh();
    _statusSubscription = PlatformBridge.events.listen((status) {
      if (!mounted) return;
      final wasTesting = _testing;
      setState(() {
        _connected = status['running'] == true;
        _testing = status['testing'] == true;
        _selectedGuid = status['selectedGuid']?.toString() ?? '';
        _selectedName = status['selectedName']?.toString() ?? '';
      });
      if (wasTesting && !_testing) _refresh();
    });
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    unawaited(PlatformBridge.shutdown());
    super.dispose();
  }

  Future<void> _refresh() async {
    final values = await Future.wait([
      PlatformBridge.getStatus(),
      PlatformBridge.getServers(),
      PlatformBridge.getSubscriptions(),
    ]);
    if (!mounted) return;
    setState(() {
      _connected = values[0]['running'] == true;
      _testing = values[0]['testing'] == true;
      _selectedGuid = values[0]['selectedGuid']?.toString() ?? '';
      _selectedName = values[0]['selectedName']?.toString() ?? '';
      _servers = (values[1]['servers'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, Object?>.from(item))
          .toList();
      _subscriptions = (values[2]['subscriptions'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, Object?>.from(item))
          .toList();
    });
  }

  Future<void> _run(
    Future<Map<String, Object?>> Function() action,
    String success,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    Map<String, Object?> result;
    try {
      result = await action();
    } catch (error) {
      result = <String, Object?>{'ok': false, 'message': error.toString()};
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final strings = LinoStrings.of(context);
    final message = result['message']?.toString();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result['ok'] == true
          ? (message?.isNotEmpty == true ? message! : success)
          : (message?.isNotEmpty == true ? message! : strings.actionFailed)),
      behavior: SnackBarBehavior.floating,
    ));
    await _refresh();
  }

  Future<void> _addSubscription(String url) async {
    await _run(() => PlatformBridge.addSubscription(url), LinoStrings.of(context).subscriptionAdded);
  }

  Future<void> _refreshSubscriptions() async {
    await _run(PlatformBridge.refreshSubscriptions, LinoStrings.of(context).subscriptionsUpdated);
  }

  Future<void> _selectServer(String guid) async {
    await _run(() => PlatformBridge.selectServer(guid), LinoStrings.of(context).serverSelected);
  }

  Future<void> _scanQr() async {
    if (_busy) return;
    final scanned = await PlatformBridge.scanQr();
    if (!mounted) return;
    if (scanned['reason'] == 'qr_scan_cancelled') return;
    final content = scanned['content']?.toString().trim() ?? '';
    if (scanned['ok'] != true || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(LinoStrings.of(context).invalidQrContent)),
      );
      return;
    }
    await _run(
      () => PlatformBridge.importConfig(content),
      LinoStrings.of(context).qrImported,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = LinoStrings.of(context);
    final pages = <Widget>[
      HomeScreen(
        onConnect: () => _run(PlatformBridge.connect, strings.connectionRequested),
        onDisconnect: () => _run(PlatformBridge.disconnect, strings.disconnectionRequested),
        onSmartConnect: () => _run(PlatformBridge.smartConnect, strings.smartTestsStarted),
        connected: _connected,
        testing: _testing,
        busy: _busy,
        serverCount: _servers.length,
        selectedServer: _selectedName,
        selectedDelay: _selectedDelay,
      ),
      ServersScreen(
        servers: _servers,
        selectedGuid: _selectedGuid,
        onSelect: _selectServer,
        onTestAll: () => _run(PlatformBridge.testAllServers, strings.testsStarted),
      ),
      SubscriptionsScreen(
        subscriptions: _subscriptions,
        onAdd: _addSubscription,
        onRefresh: _refreshSubscriptions,
        onImport: (content) => _run(
          () => PlatformBridge.importConfig(content),
          strings.contentImported,
        ),
        onScanQr: _scanQr,
      ),
      SettingsScreen(
        themeMode: widget.themeMode,
        palette: widget.palette,
        onAppearanceChanged: widget.onAppearanceChanged,
        onLanguageChanged: widget.onLanguageChanged,
      ),
    ];
    return Directionality(
      textDirection: strings.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Row(children: [
            if (MediaQuery.sizeOf(context).width >= 900)
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (value) => setState(() => _index = value),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  NavigationRailDestination(icon: const Icon(Icons.dashboard_rounded), label: Text(strings.home)),
                  NavigationRailDestination(icon: const Icon(Icons.dns_rounded), label: Text(strings.servers)),
                  NavigationRailDestination(icon: const Icon(Icons.link_rounded), label: Text(strings.subscriptions)),
                  NavigationRailDestination(icon: const Icon(Icons.tune_rounded), label: Text(strings.settings)),
                ],
              ),
            Expanded(child: IndexedStack(index: _index, children: pages)),
          ]),
        ),
        bottomNavigationBar: MediaQuery.sizeOf(context).width < 900
            ? NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (value) => setState(() => _index = value),
                destinations: [
                  NavigationDestination(icon: const Icon(Icons.dashboard_rounded), label: strings.home),
                  NavigationDestination(icon: const Icon(Icons.dns_rounded), label: strings.servers),
                  NavigationDestination(icon: const Icon(Icons.link_rounded), label: strings.subscriptions),
                  NavigationDestination(icon: const Icon(Icons.tune_rounded), label: strings.settings),
                ],
              )
            : null,
      ),
    );
  }
}
