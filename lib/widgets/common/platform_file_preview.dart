// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';

class PlatformFilePreview extends StatelessWidget {
  final BoxFit fit;

  final PlatformFile file;

  final double? width;
  final double? height;

  const PlatformFilePreview({
    super.key,
    required this.file,

    this.width,
    this.height,
    this.fit = .cover,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb && file.path != null) {
      return Image.network(file.path!, width: width, height: height, fit: fit);
    }

    if (!kIsWeb && file.path != null) {
      return Image.file(
        File(file.path ?? ''),
        width: width,
        height: height,
        fit: fit,
      );
    }

    return FutureBuilder(
      future: file.readAsBytes(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(width: width, height: height);
        }

        return Image.memory(
          snapshot.data!,
          width: width,
          height: height,
          fit: fit,
        );
      },
    );
  }
}
