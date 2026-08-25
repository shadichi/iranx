// Dart imports:
import 'dart:async';
import 'dart:developer';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:share_plus/share_plus.dart';

// Project imports:
import '/../controllers/http/http_controller.dart';

import 'download_utils_stub.dart'
    if (dart.library.html) 'download_utils_web.dart';

typedef DownloadProgress =
    void Function(int total, int downloaded, double progress);

class DownloadManagerController {
  bool downloading = false;
  double dlProgress = 0;
  int contentLength = 0;
  int downloadedBytes = 0;
  Uint8List? uint8list;
  String url = '';

  Future<bool> downloadAndShare(
    String fileUrl,
    String fileName,
    String? mimeType,
    BuildContext context,
  ) async {
    uint8list = null;
    dlProgress = 0;
    contentLength = 0;
    downloadedBytes = 0;
    downloading = true;
    url = fileUrl;
    try {
      final fileBytes = await HttpDownloader.download(url, (
        total,
        downloaded,
        progress,
      ) {
        contentLength = total;
        downloadedBytes = downloaded;
        dlProgress = progress;
      });
      return await shareFile(fileBytes, fileName, mimeType, context);
    } catch (e) {
      log(e.toString());
    }
    downloading = false;
    return false;
  }

  Future<bool> shareFile(
    Uint8List fileBytes,
    String fileName,
    String? mimType,
    BuildContext context,
  ) async {
    if (kIsWeb) {
      // On web: trigger file download instead of sharing
      downloadFileWeb(
        fileBytes,
        fileName,
        mimType ?? 'application/octet-stream',
      );
      return true;
    } else {
      final box = context.findRenderObject() as RenderBox?;

      // On mobile: use SharePlus as usual
      final params = ShareParams(
        files: [
          XFile.fromData(
            fileBytes,
            name: fileName,
            lastModified: DateTime.now(),
            mimeType: mimType,
          ),
        ],
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
      );

      final shareResult = await SharePlus.instance.share(params);

      return shareResult.status.name == 'success';
    }
  }
}

class HttpDownloader {
  static Future<Uint8List> download(
    String url,
    DownloadProgress downloadProgress,
  ) async {
    final dio = Dio();
    final response = await dio.get(
      url,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          downloadProgress(total, received, (received / total) * 100);
        }
      },
      options: Options(
        responseType: ResponseType.stream,
        followRedirects: false,
        headers: HttpController().getHeader(needAuth: true),
      ),
    );

    int downloadedBytes = 0;
    List<List<int>> chunkList = [];

    await for (List<int> chunk in response.data.stream) {
      final contentLength = response.headers.map['content-length']?.first;
      final progress = (downloadedBytes / int.parse(contentLength!)) * 100;
      downloadProgress(int.parse(contentLength), downloadedBytes, progress);
      chunkList.add(chunk);
      downloadedBytes += chunk.length;
    }

    final contentLength = response.headers.map['content-length']?.first;
    final progress = (downloadedBytes / int.parse(contentLength!)) * 100;
    downloadProgress(int.parse(contentLength), downloadedBytes, progress);

    int start = 0;
    final bytes = Uint8List(int.parse(contentLength));

    for (var chunk in chunkList) {
      bytes.setRange(start, start + chunk.length, chunk);
      start += chunk.length;
    }

    return bytes;
  }
}
