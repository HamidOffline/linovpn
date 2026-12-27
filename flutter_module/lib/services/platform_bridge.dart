import 'dart:async';
import 'package:flutter/services.dart';

class PlatformBridge {
  static const _channel = MethodChannel('com.linovpn/platform/v1');
  static const _events = EventChannel('com.linovpn/events/v1');
  static Stream<Map<String, Object?>> get events => _events
      .receiveBroadcastStream()
      .where((event) => event is Map)
      .map((event) => Map<String, Object?>.from(event as Map));

  static Future<Map<String, Object?>> invoke(
    String method, [
    Map<String, Object?> arguments = const {},
  ]) async {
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

  static Future<Map<String, Object?>> getCapabilities() => invoke('getCapabilities');
  static Future<Map<String, Object?>> getStatus() => invoke('getStatus');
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
}
