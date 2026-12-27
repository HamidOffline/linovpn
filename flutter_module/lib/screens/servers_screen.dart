import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Row(children: [
        const Expanded(child: Text('سرورها', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900))),
        IconButton(onPressed: onTestAll, tooltip: 'تست همه سرورها', icon: const Icon(Icons.speed_rounded)),
      ]),
      const SizedBox(height: 6),
      Text(servers.length.toString() + ' سرور از موتور اصلی v2rayNG', style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 18),
      if (servers.isEmpty)
        const Card(child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('هنوز سروری وارد نشده است')),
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
                ? server['name'].toString() : 'سرور بدون نام'),
            subtitle: Text([
              server['type']?.toString() ?? '',
              server['server']?.toString() ?? '',
              server['port']?.toString() ?? '',
            ].where((part) => part.isNotEmpty).join(' • '), textDirection: TextDirection.ltr),
            trailing: Text(
              ((server['delay'] as num?)?.toInt() ?? 0) <= 0
                  ? '—' : (server['delay'] as num).toInt().toString() + ' ms',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
    ],
  );
}
