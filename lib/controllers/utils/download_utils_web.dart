// file_utils_web.dart

// Dart imports:
import 'dart:js_interop';
import 'dart:typed_data';

// Package imports:
import 'package:web/web.dart' as web;

// Project imports:
import '../../global_configs.dart';

void downloadFileWeb(Uint8List bytes, String fileName, String mimeType) {
  customLogger.info('Start Downloading for web');
  try {
    // Convert bytes to JS Uint8Array
    final jsBytes = bytes.toJS;

    // Construct a JS array containing the Uint8Array
    final parts = <JSAny>[jsBytes].toJS;

    // Create the Blob from parts
    final blob = web.Blob(parts, web.BlobPropertyBag(type: mimeType));

    // Create a blob URL
    final url = web.URL.createObjectURL(blob);

    // Create anchor element for download
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName
      ..style.display = 'none';

    // Append to document and trigger click
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();

    // Clean up
    web.URL.revokeObjectURL(url);
  } catch (e) {
    customLogger.error('Error Downloading for web : ${e.toString()}');
  }
}
