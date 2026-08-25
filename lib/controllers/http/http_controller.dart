// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../res/market_names.dart';
import '../authentication/auth_controller.dart';
import '../config_controller.dart';
import '/../controllers/server_controller.dart';
import '/../res/key/all_controllers_key.dart';

class HttpController {
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );
  ConfigController configController = Get.find(
    tag: AllControllersKey.configControllerKey,
  );

  Map<String, String> getHeader({
    bool needAuth = true,
    bool needCasToken = false,
    // bool needSecretsInfo = false,
  }) {
    return {
      'Content-Type': 'application/json',
      'accept': 'application/json',
      'client-type': 'app',
      'ic-api-version': '4.1.0',
      'package-version': "${configController.appVersion?.version}",
      'package-name': configController.applicationPackageName,
      if (needAuth) 'Authorization': 'Bearer ${authController.token}',
      //if (needAuth) 'Cookie': 'customer_access_token=${authController.token}',
      if (needCasToken) 'Authorization': 'Bearer ${authController.casToken}',
      // if (needSecretsInfo) 'client-id': serverController.server.clientId,
      // if (needSecretsInfo) 'secret-key': serverController.server.secretKey,
    };
  }

  String setBody({required Map<dynamic, dynamic> body}) {
    body['client_type'] = 'app';
    body['market_slug'] =
        configController.appVersion?.market.marketName.name ??
        MarketNames.googlePlay.name;
    return json.encode(body);
  }
}
