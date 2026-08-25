// Dart imports:
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

// Flutter imports:
import 'package:flutter/material.dart';

class DominantColorExtractor {
  /// Extracts the dominant color from an image provided as a NetworkImage.
  static Future<Color> fromNetworkImage(String imageUrl) async {
    final imageProvider = NetworkImage(imageUrl);
    final completer = Completer<ui.Image>();

    // Resolve the image and get ui.Image
    imageProvider
        .resolve(const ImageConfiguration())
        .addListener(
          ImageStreamListener(
            (ImageInfo info, bool _) => completer.complete(info.image),
            onError: (error, _) => completer.completeError(
              Exception('Failed to load image: $error'),
            ),
          ),
        );

    final ui.Image image = await completer.future;

    // Get raw pixel data
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    if (byteData == null) {
      throw Exception('Failed to extract pixel data from image.');
    }

    return _calculateDominantColor(byteData);
  }

  /// Calculates the dominant color from raw pixel data.
  static Color _calculateDominantColor(ByteData byteData) {
    final Uint8List pixels = byteData.buffer.asUint8List();
    int red = 0, green = 0, blue = 0, count = 0;

    for (int i = 0; i < pixels.length; i += 4) {
      red += pixels[i]; // R
      green += pixels[i + 1]; // G
      blue += pixels[i + 2]; // B
      count++;
    }

    // Calculate the average color
    final avgRed = (red / count).clamp(0, 255).round();
    final avgGreen = (green / count).clamp(0, 255).round();
    final avgBlue = (blue / count).clamp(0, 255).round();

    //Higher the boost, darker the color
    //Lower the boost, lighter the color
    const brightnessBoost = 30;

    return Color.fromRGBO(
      (avgRed + brightnessBoost).clamp(0, 255),
      (avgGreen + brightnessBoost).clamp(0, 255),
      (avgBlue + brightnessBoost).clamp(0, 255),
      1,
    );
  }
}
