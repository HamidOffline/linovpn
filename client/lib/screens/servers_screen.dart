import 'package:flutter/material_ui.dart';

class ServersScreen extends StatelessWidget {
  const ServersScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const Text('سرورها', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('فهرست سرورها پس از اتصال موتور و همگام‌سازی اشتراک نمایش داده می‌شود.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 22),
      Card(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Icon(Icons.dns_outlined, size: 42, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          const Text('هنوز سروری بارگذاری نشده', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('هیچ سرور آزمایشی یا ساختگی نمایش داده نمی‌شود.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
      )),
    ],
  );
}
