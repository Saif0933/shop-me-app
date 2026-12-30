import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';

ImageProvider profileImage(String? photo) => photo == null
    ? const AssetImage('assets/images/account-portrait.jpg')
    : MemoryImage(base64Decode(photo));

// Keep only a thumbnail in the account's local JSON, without EXIF metadata.
Future<String> profileThumbnail(Uint8List bytes) async {
  const limit = 420;
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(bytes),
    getTargetSize: (width, height) {
      if (width <= limit && height <= limit) return const ui.TargetImageSize();
      return width >= height
          ? const ui.TargetImageSize(width: limit)
          : const ui.TargetImageSize(height: limit);
    },
  );
  try {
    final frame = await codec.getNextFrame();
    try {
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FormatException('Could not read photo');
      return base64Encode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
