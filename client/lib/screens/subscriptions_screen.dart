import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import '../services/qr_image_decoder.dart';
import '../services/platform_bridge.dart';
import 'package:flutter/services.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({
    super.key,
    required this.subscriptions,
    required this.onAdd,
    required this.onRefresh,
    required this.onImport,
  });

  final List<Map<String, Object?>> subscriptions;
  final Future<void> Function(String) onAdd;
  final Future<void> Function() onRefresh;
  final Future<void> Function(String) onImport;

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final value = _controller.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لینک معتبر HTTP یا HTTPS وارد کنید.')),
      );
      return;
    }
    setState(() => _busy = true);
    await widget.onAdd(value);
    if (!mounted) return;
    _controller.clear();
    setState(() => _busy = false);
  }

  Future<void> _pickConfigFile() async {
    const group = XTypeGroup(
      label: 'VPN configuration',
      extensions: <String>['txt', 'json', 'conf', 'yaml', 'yml'],
    );
    final file = await openFile(acceptedTypeGroups: <XTypeGroup>[group]);
    if (file == null) return;
    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فایل انتخاب‌شده خالی است.')),
        );
        return;
      }
      await widget.onImport(content);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خواندن فایل انجام نشد: $error')),
      );
    }
  }

  Future<void> _scanQr() async {
    if (!io.Platform.isAndroid || _busy) return;
    setState(() => _busy = true);
    try {
      final result = await PlatformBridge.scanQr();
      if (result['ok'] == true) {
        final content = result['content']?.toString() ?? '';
        if (content.isNotEmpty) await widget.onImport(content);
      } else if (result['reason'] != 'qr_scan_cancelled' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'اسکن QR انجام نشد.')),
        );
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اسکن QR انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickQrImage() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      const group = XTypeGroup(
        label: 'QR image',
        extensions: <String>['png', 'jpg', 'jpeg', 'webp', 'bmp', 'gif'],
      );
      final file = await openFile(acceptedTypeGroups: <XTypeGroup>[group]);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final content = await decodeQrImage(bytes);
      if (content == null || content.trim().isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('کد QR معتبری در تصویر پیدا نشد.')),
        );
        return;
      }
      await widget.onImport(content);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خواندن تصویر QR انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pasteImport() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('متنی در کلیپ‌بورد پیدا نشد.')),
      );
      return;
    }
    await widget.onImport(text);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Row(children: [
        const Expanded(child: Text('اشتراک‌ها', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900))),
        IconButton(onPressed: _busy ? null : widget.onRefresh, tooltip: 'به‌روزرسانی همه', icon: const Icon(Icons.sync_rounded)),
      ]),
      const SizedBox(height: 6),
      const Text('افزودن و همگام‌سازی مستقیم با مدیریت اشتراک موتور اصلی', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 22),
      TextField(
        controller: _controller,
        keyboardType: TextInputType.url,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.link_rounded), hintText: 'https://example.com/subscription'),
        onSubmitted: (_) => _add(),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: _busy ? null : _add,
        icon: const Icon(Icons.add_link_rounded),
        label: Text(_busy ? 'در حال دریافت…' : 'افزودن و دریافت سرورها'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _busy ? null : _pasteImport,
        icon: const Icon(Icons.content_paste_go_rounded),
        label: const Text('وارد کردن از کلیپ‌بورد'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _busy ? null : _pickConfigFile,
        icon: const Icon(Icons.folder_open_rounded),
        label: const Text('انتخاب فایل کانفیگ'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _busy ? null : _pickQrImage,
        icon: const Icon(Icons.image_search_rounded),
        label: const Text('وارد کردن QR از تصویر'),
      ),
      if (io.Platform.isAndroid) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _scanQr,
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: const Text('اسکن QR با دوربین'),
        ),
      ],
      const SizedBox(height: 22),
      for (final item in widget.subscriptions)
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.link_rounded),
            title: Text(item['name']?.toString().isNotEmpty == true
                ? item['name'].toString() : 'اشتراک'),
            subtitle: Text(item['url']?.toString() ?? '', textDirection: TextDirection.ltr,
              maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text((item['serverCount'] ?? 0).toString() + ' سرور'),
          ),
        ),
      if (widget.subscriptions.isEmpty)
        const Card(child: Padding(
          padding: EdgeInsets.all(22),
          child: Center(child: Text('هنوز اشتراکی اضافه نشده', style: TextStyle(color: Colors.grey))),
        )),
    ],
  );
}
