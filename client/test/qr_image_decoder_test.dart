import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:linovpn_client/services/qr_image_decoder.dart';
import 'package:zxing2/qrcode.dart';

void main() {
  test('decodes a QR image payload without blocking the UI isolate', () async {
    const payload = 'vless://test-profile@vpn.example:443';
    final matrix = Encoder.encode(payload, ErrorCorrectionLevel.h).matrix!;
    const scale = 6;
    final qrImage = img.Image(
      width: matrix.width * scale,
      height: matrix.height * scale,
    );
    img.fill(qrImage, color: img.ColorRgb8(255, 255, 255));
    for (var x = 0; x < matrix.width; x++) {
      for (var y = 0; y < matrix.height; y++) {
        if (matrix.get(x, y) == 1) {
          img.fillRect(
            qrImage,
            x1: x * scale,
            y1: y * scale,
            x2: x * scale + scale - 1,
            y2: y * scale + scale - 1,
            color: img.ColorRgb8(0, 0, 0),
          );
        }
      }
    }
    final png = Uint8List.fromList(img.encodePng(qrImage));

    expect(await decodeQrImage(png), payload);
  });

  test('rejects empty or oversized image input', () async {
    expect(await decodeQrImage(Uint8List(0)), isNull);
    expect(await decodeQrImage(Uint8List(20 * 1024 * 1024 + 1)), isNull);
  });
}
