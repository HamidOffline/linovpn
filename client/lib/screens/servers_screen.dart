import 'package:flutter/material.dart';
import '../lino_strings.dart';

class ServersScreen extends StatelessWidget {
  const ServersScreen({
    super.key,
    required this.servers,
    required this.selectedGuid,
    required this.onSelect,
    required this.onTestAll,
  });

  final List<Map<String, Object?>> servers;
  final String selectedGuid;
  final ValueChanged<String> onSelect;
  final VoidCallback onTestAll;

  @override
  Widget build(BuildContext context) {
    final strings = LinoStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Row(children: [
          Expanded(child: Text(strings.servers, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900))),
          IconButton(onPressed: onTestAll, tooltip: strings.testAllServers, icon: const Icon(Icons.speed_rounded)),
        ]),
        const SizedBox(height: 6),
        Text(strings.serverCount(servers.length), style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 18),
        if (servers.isEmpty)
          Card(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(strings.noServers)),
          )),
        for (final server in servers)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => onSelect(server['guid']?.toString() ?? ''),
              leading: Icon(
                server['guid'] == selectedGuid ? Icons.radio_button_checked : Icons.dns_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(server['name']?.toString().isNotEmpty == true
                  ? server['name'].toString() : strings.unnamedServer),
              subtitle: Text([
                server['type']?.toString() ?? '',
                server['server']?.toString() ?? '',
                server['port']?.toString() ?? '',
              ].where((part) => part.isNotEmpty).join(' • '), textDirection: TextDirection.ltr),
              trailing: Text(
                ((server['delay'] as num?)?.toInt() ?? 0) <= 0
                    ? '—' : strings.latencyValue((server['delay'] as num).toInt()),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }
}
