// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../global_configs.dart';
import '../models/terms_and_condition/terms_and_conditions.dart';
import '/../controllers/server_controller.dart';
import '/../res/key/all_controllers_key.dart';
import 'http/http_controller.dart';

class TermsAndConditionsController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = nullString;

  String get apiMessage => _apiMessage;

  Future<TermsAndConditions?> getTermsAndConditions() async {
    Completer<TermsAndConditions?> result = Completer();

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: '${serverController.server.strapiServerAddress}term?populate=*',
      headers: HttpController().getHeader(needAuth: false),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(null);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(null);
      },
      onSuccess: (response) {
        result.complete(TermsAndConditions.fromJson(response.data['data']));
      },
    );

    return result.future;
  }
}
