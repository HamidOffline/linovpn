import 'package:flutter/material_ui.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  final _controller = TextEditingController();
  final List<String> _subscriptions = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    final uri = Uri.tryParse(value);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لینک معتبر HTTP یا HTTPS وارد کنید.')));
      return;
    }
    setState(() {
      if (!_subscriptions.contains(value)) _subscriptions.add(value);
      _controller.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لینک در فهرست موقت این صفحه ثبت شد؛ همگام‌سازی تا اتصال موتور غیرفعال است.')));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const Text('اشتراک‌ها', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('لینک اشتراک را وارد کنید؛ دریافت و تبدیل واقعی به اتصال موتور بومی نیاز دارد.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 22),
      TextField(
        controller: _controller,
        keyboardType: TextInputType.url,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.link_rounded), hintText: 'https://example.com/subscription'),
        onSubmitted: (_) => _add(),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add_link_rounded), label: const Text('افزودن لینک')),
      const SizedBox(height: 22),
      for (final item in _subscriptions)
        Card(
          child: ListTile(
            leading: const Icon(Icons.link_rounded),
            title: Text(item, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: const Text('ذخیره موقت در رابط کاربری'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => setState(() => _subscriptions.remove(item)),
            ),
          ),
        ),
      if (_subscriptions.isEmpty)
        const Card(child: Padding(
          padding: EdgeInsets.all(22),
          child: Center(child: Text('هنوز لینکی اضافه نشده', style: TextStyle(color: Colors.grey))),
        )),
    ],
  );
}
