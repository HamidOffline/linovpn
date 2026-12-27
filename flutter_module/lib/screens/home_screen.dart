import 'package:flutter/material.dart';
import '../lino_strings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onConnect,
    required this.onDisconnect,
    required this.onSmartConnect,
    required this.connected,
    required this.testing,
    required this.busy,
    required this.serverCount,
    required this.selectedServer,
    required this.selectedDelay,
  });

  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  final VoidCallback onSmartConnect;
  final bool connected;
  final bool testing;
  final bool busy;
  final int serverCount;
  final String selectedServer;
  final int selectedDelay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = LinoStrings.of(context);
    final accent = theme.colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(Icons.bolt_rounded, color: accent, size: 28),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LinoVPN', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                Text(strings.secureSmartConnection, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            const Spacer(),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          ],
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [accent.withValues(alpha: .28), theme.colorScheme.surfaceContainerHighest],
            ),
            border: Border.all(color: accent.withValues(alpha: .2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: connected ? const Color(0xFF39C98A) : const Color(0xFFE5A94F),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.connectionStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    testing ? strings.testing : (connected ? strings.connected : strings.disconnected),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: testing ? Colors.amber : (connected ? const Color(0xFF39C98A) : Colors.orange),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 154,
                  height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: accent.withValues(alpha: .35), width: 1.5),
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: .12), blurRadius: 35, spreadRadius: 8)],
                  ),
                  child: Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
                      child: Icon(connected ? Icons.shield_rounded : Icons.power_settings_new_rounded,
                        color: Colors.black87, size: 54),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Center(child: Text(
                testing ? strings.checkingServers : (connected ? strings.connectionEstablished : strings.notConnected),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              )),
              const SizedBox(height: 6),
              Center(child: Text(
                selectedServer.isEmpty ? strings.selectServerHint : selectedServer,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              )),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: busy || (!connected && testing) ? null : (connected ? onDisconnect : onConnect),
                  icon: Icon(connected ? Icons.power_settings_new_rounded : Icons.bolt_rounded),
                  label: Text(busy ? strings.running : (connected ? strings.disconnect : strings.connect)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: busy || testing ? null : onSmartConnect,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(strings.findBestServer),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(strings.overview, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _MetricCard(icon: Icons.dns_rounded, title: strings.servers, value: serverCount.toString(), subtitle: strings.importedProfiles)),
          const SizedBox(width: 12),
          Expanded(child: _MetricCard(
            icon: Icons.speed_rounded,
            title: strings.latency,
            value: selectedDelay > 0 ? strings.latencyValue(selectedDelay) : '—',
            subtitle: selectedDelay > 0 ? strings.lastRealTest : strings.notTested,
          )),
        ]),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.title, required this.value, required this.subtitle});
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ]),
      ),
    );
  }
}
