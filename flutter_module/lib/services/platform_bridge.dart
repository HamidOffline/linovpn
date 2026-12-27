import 'dart:async';
import 'dart:io' as io;
import 'package:flutter/services.dart';
import 'windows_native_bridge.dart';

class PlatformBridge {
  static const _channel = MethodChannel('com.linovpn/platform/v1');
  static const _events = EventChannel('com.linovpn/events/v1');
  static Stream<Map<String, Object?>> get events => io.Platform.isWindows
      ? Stream<Map<String, Object?>>.periodic(
          const Duration(seconds: 1),
          (_) => <String, Object?>{},
        )
          .asyncMap((_) => WindowsNativeBridge.instance.invoke('getStatus'))
      : _events.receiveBroadcastStream()
          .where((event) => event is Map)
          .map((event) => Map<String, Object?>.from(event as Map));

  static Future<Map<String, Object?>> invoke(
    String method, [
    Map<String, Object?> arguments = const {},
  ]) async {
    if (io.Platform.isWindows) {
      return WindowsNativeBridge.instance.invoke(method, arguments);
    }
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(method, arguments);
      return result ?? <String, Object?>{'ok': false, 'reason': 'empty_response'};
    } on MissingPluginException {
      return <String, Object?>{'ok': false, 'reason': 'native_bridge_not_installed'};
    } on PlatformException catch (error) {
      return <String, Object?>{
        'ok': false,
        'reason': error.code,
        'message': error.message,
      };
    }
  }

  static Future<Map<String, Object?>> scanQr() => invoke('scanQr');
  static Future<Map<String, Object?>> getCapabilities() => invoke('getCapabilities');
  static Future<Map<String, Object?>> getStatus() => invoke('getStatus');
  static Future<Map<String, Object?>> scanQr() => invoke('scanQr');
  static Future<Map<String, Object?>> getServers() => invoke('getServers');
  static Future<Map<String, Object?>> getSubscriptions() => invoke('getSubscriptions');
  static Future<Map<String, Object?>> connect() => invoke('connect');
  static Future<Map<String, Object?>> smartConnect() => invoke('smartConnect');
  static Future<Map<String, Object?>> disconnect() => invoke('disconnect');
  static Future<Map<String, Object?>> testAllServers() => invoke('testAllServers');
  static Future<Map<String, Object?>> addSubscription(String url) =>
      invoke('addSubscription', {'url': url});
  static Future<Map<String, Object?>> refreshSubscriptions() => invoke('refreshSubscriptions');
  static Future<Map<String, Object?>> selectServer(String guid) =>
      invoke('selectServer', {'guid': guid});
  static Future<Map<String, Object?>> importConfig(String content) =>
      invoke('importConfig', {'content': content});
  static Future<Map<String, Object?>> openNativeApp() => invoke('openNativeApp');
  static Future<void> shutdown() async {
    if (io.Platform.isWindows) await WindowsNativeBridge.instance.shutdown();
  }
}
