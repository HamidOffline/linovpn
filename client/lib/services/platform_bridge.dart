import 'package:flutter/services.dart';

class PlatformBridge {
  static const _channel = MethodChannel('com.linovpn/platform/v1');

  static Future<Map<String, Object?>> invoke(
    String method, [
    Map<String, Object?> arguments = const {},
  ]) async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        method,
        arguments,
      );
      return result ?? <String, Object?>{'ok': false, 'reason': 'empty_response'};
    } on MissingPluginException {
      return <String, Object?>{
        'ok': false,
        'reason': 'native_bridge_not_installed',
      };
    } on PlatformException catch (error) {
      return <String, Object?>{
        'ok': false,
        'reason': error.code,
        'message': error.message,
      };
    }
  }

  static Future<Map<String, Object?>> getCapabilities() =>
      invoke('getCapabilities');

  static Future<Map<String, Object?>> connect() => invoke('connect');

  static Future<Map<String, Object?>> disconnect() => invoke('disconnect');
}
