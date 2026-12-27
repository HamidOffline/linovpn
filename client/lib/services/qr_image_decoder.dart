import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';

Future<String?> decodeQrImage(Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > 20 * 1024 * 1024) {
    return Future<String?>.value(null);
  }
  return compute(_decodeQrImageInIsolate, bytes);
}

String? _decodeQrImageInIsolate(Uint8List bytes) {
  try {
    img.Decoder.defaultMaxPixels = 25 * 1024 * 1024;
    final decoded = img.decodeImage(bytes, frame: 0);
    if (decoded == null) return null;
    final rgba = decoded.convert(numChannels: 4);
    final pixels = rgba
        .getBytes(order: img.ChannelOrder.bgra)
        .buffer
        .asInt32List();
    final source = RGBLuminanceSource(decoded.width, decoded.height, pixels);
    final bitmap = BinaryBitmap(HybridBinarizer(source));
    return QRCodeReader().decode(bitmap).text;
  } catch (_) {
    return null;
  }
}
