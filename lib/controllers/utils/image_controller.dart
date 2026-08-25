// Dart imports:
import 'dart:async';

// Package imports:
import 'package:dio/dio.dart' as dio;
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';

// Project imports:
import '../../models/uploaded_image.dart';
import '/../controllers/http/http_controller.dart';
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';

class ImageController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = nullString;

  final List<UploadedImage> _uploadedImageList = [];

  String get apiMessage => _apiMessage;

  List<UploadedImage> get uploadedImageList => _uploadedImageList;

  Future<bool> uploadImages(
    List<PlatformFile> platformFiles, {
    required Map<String, String> requestFields,
  }) async {
    final result = Completer<bool>();

    _uploadedImageList.clear();
    var formData = dio.FormData.fromMap({});
    dio.Dio().options.headers = HttpController().getHeader(needAuth: true);

    for (var key in requestFields.keys) {
      formData.fields.add(MapEntry(key, requestFields[key]!));
    }

    // Add files to the FormData
    for (var platformFile in platformFiles) {
      try {
        final bytes = await platformFile.readAsBytes();
        formData.files.add(
          MapEntry(
            'media[]',
            dio.MultipartFile.fromBytes(
              bytes,
              filename: platformFile.name,
              contentType: MediaType('image', platformFile.extension!),
            ),
          ),
        );
      } catch (_) {
        if (platformFile.path != null) {
          formData.files.add(
            MapEntry(
              'media[]',
              await dio.MultipartFile.fromFile(
                platformFile.path!,
                filename: platformFile.name,
                contentType: MediaType('image', platformFile.extension!),
              ),
            ),
          );
        } else {
          result.complete(false);
          return result.future;
        }
      }
    }

    try {
      final response = await dio.Dio().post(
        '${serverController.server.serverAddress}media',
        data: formData,
        options: dio.Options(
          headers: HttpController().getHeader(needAuth: true),
        ),
      );

      if (response.statusCode == 201) {
        for (var img in response.data['data']) {
          _uploadedImageList.add(UploadedImage.fromJson(img));
        }
        result.complete(true);
      } else {
        _apiMessage = response.data['message'];
        result.complete(false);
      }
    } catch (error) {
      _apiMessage = 'error_occurred'.tr;
      result.complete(false);
    }
    return result.future;
  }
}
