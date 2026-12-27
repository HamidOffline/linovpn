import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

import '../lino_strings.dart';
import '../services/platform_bridge.dart';
import '../services/qr_image_decoder.dart';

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
    final strings = LinoStrings.of(context);
    final value = _controller.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(strings.validUrl)));
      return;
    }
    setState(() => _busy = true);
    await widget.onAdd(value);
    if (!mounted) return;
    _controller.clear();
    setState(() => _busy = false);
  }

  Future<void> _pickConfigFile() async {
    final strings = LinoStrings.of(context);
    final group = XTypeGroup(
      label: 'VPN configuration',
      extensions: const <String>['txt', 'json', 'conf', 'yaml', 'yml'],
    );
    final file = await openFile(acceptedTypeGroups: <XTypeGroup>[group]);
    if (file == null) return;
    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.emptyFile)),
        );
        return;
      }
      await widget.onImport(content);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.fileError(error))),
      );
    }
  }

  Future<void> _scanQr() async {
    if (!io.Platform.isAndroid || _busy) return;
    final strings = LinoStrings.of(context);
    setState(() => _busy = true);
    try {
      final result = await PlatformBridge.scanQr();
      if (result['ok'] == true) {
        final content = result['content']?.toString() ?? '';
        if (content.isNotEmpty) await widget.onImport(content);
      } else if (result['reason'] != 'qr_scan_cancelled' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? strings.qrScanFailed)),
        );
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.qrError(error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickQrImage() async {
    if (_busy) return;
    final strings = LinoStrings.of(context);
    setState(() => _busy = true);
    try {
      final group = XTypeGroup(
        label: 'QR image',
        extensions: const <String>['png', 'jpg', 'jpeg', 'webp', 'bmp', 'gif'],
      );
      final file = await openFile(acceptedTypeGroups: <XTypeGroup>[group]);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final content = await decodeQrImage(bytes);
      if (content == null || content.trim().isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.qrNotFound)),
        );
        return;
      }
      await widget.onImport(content);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.qrError(error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pasteImport() async {
    final strings = LinoStrings.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.emptyClipboard)),
      );
      return;
    }
    await widget.onImport(text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = LinoStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Row(children: [
          Expanded(child: Text(strings.subscriptions, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900))),
          IconButton(onPressed: _busy ? null : widget.onRefresh, tooltip: strings.refreshAll, icon: const Icon(Icons.sync_rounded)),
        ]),
        const SizedBox(height: 6),
        Text(strings.subscriptionDescription, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 22),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(prefixIcon: const Icon(Icons.link_rounded), hintText: strings.subscriptionUrlHint),
          onSubmitted: (_) => _add(),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _add,
          icon: const Icon(Icons.add_link_rounded),
          label: Text(_busy ? strings.fetching : strings.addAndFetch),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pasteImport,
          icon: const Icon(Icons.content_paste_go_rounded),
          label: Text(strings.importClipboard),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickConfigFile,
          icon: const Icon(Icons.folder_open_rounded),
          label: Text(strings.chooseConfigFile),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pickQrImage,
          icon: const Icon(Icons.image_search_rounded),
          label: Text(strings.importQrImage),
        ),
        if (io.Platform.isAndroid) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _scanQr,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: Text(strings.scanQrCamera),
          ),
        ],
        const SizedBox(height: 22),
        for (final item in widget.subscriptions)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.link_rounded),
              title: Text(item['name']?.toString().isNotEmpty == true
                  ? item['name'].toString() : strings.subscriptionName),
              subtitle: Text(item['url']?.toString() ?? '', textDirection: TextDirection.ltr,
                maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Text(strings.serverCountForSubscription((item['serverCount'] as num?)?.toInt() ?? 0)),
            ),
          ),
        if (widget.subscriptions.isEmpty)
          Card(child: Padding(
            padding: const EdgeInsets.all(22),
            child: Center(child: Text(strings.noSubscriptions, style: const TextStyle(color: Colors.grey))),
          )),
      ],
    );
  }
}
