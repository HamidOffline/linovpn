import 'package:flutter/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onConnect});
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(Icons.bolt_rounded, color: theme.colorScheme.primary, size: 28),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LinoVPN', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                Text('اتصال هوشمند و امن', style: TextStyle(color: Colors.grey, fontSize: 12)),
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
              colors: [theme.colorScheme.primary.withValues(alpha: .28), theme.colorScheme.surfaceContainerHighest],
            ),
            border: Border.all(color: theme.colorScheme.primary.withValues(alpha: .2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10, height: 10,
                    decoration: const BoxDecoration(color: Color(0xFFE5A94F), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text('وضعیت اتصال', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Text('آماده‌به‌کار', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 154, height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.primary.withValues(alpha: .35), width: 1.5),
                    boxShadow: [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: .12), blurRadius: 35, spreadRadius: 8)],
                  ),
                  child: Center(
                    child: Container(
                      width: 120, height: 120,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colorScheme.primary),
                      child: const Icon(Icons.power_settings_new_rounded, color: Colors.black87, size: 54),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Center(child: Text('هنوز متصل نیستید', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
              const SizedBox(height: 6),
              const Center(child: Text('پس از اتصال موتور بومی، اتصال خودکار فعال می‌شود.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12))),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onConnect,
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('اتصال هوشمند'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('نمای کلی', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: _MetricCard(icon: Icons.dns_rounded, title: 'سرورها', value: '—', subtitle: 'در انتظار موتور')),
            SizedBox(width: 12),
            Expanded(child: _MetricCard(icon: Icons.speed_rounded, title: 'تأخیر', value: '—', subtitle: 'هنوز اندازه‌گیری نشده')),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: _MetricCard(icon: Icons.download_rounded, title: 'دریافت', value: '0 B', subtitle: 'این نشست')),
            SizedBox(width: 12),
            Expanded(child: _MetricCard(icon: Icons.upload_rounded, title: 'ارسال', value: '0 B', subtitle: 'این نشست')),
          ],
        ),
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
