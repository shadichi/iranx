// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../global_configs.dart';
import '../res/common/universal_converter.dart';
import '../res/crypto_module.dart';
import '../res/key/all_controllers_key.dart';
import 'http/http_controller.dart';
import 'server_controller.dart';

class StockController {
  //stock statuses
  static String inStock = "in_stock";
  static String outOfStock = "out_of_stock";

  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = '';

  String get apiMessage => _apiMessage;

  final RxBool _isProductNotificationActive = false.obs;

  RxBool get isProductNotificationActive => _isProductNotificationActive;

  //get stock status for a product for each user
  // either active or inactive the notification
  Future<bool> getStockNotificationStatus(String productId) async {
    final result = Completer<bool>();
    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}product-notification/status?module=${CryptoModule.crypto.slug}&product_id=$productId',
      onSuccess: (response) {
        _isProductNotificationActive.value =
            DynamicConverter.toNullableStringValue(
              response.data?['data']?['product_notification_status'],
            ) ==
            'activated';

        result.complete(true);
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
    );
    return result.future;
  }

  Future<bool> toggleStockStatusNotification(String productId) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      data: HttpController().setBody(
        body: {'module': 'Crypto', 'product_id': productId},
      ),
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}product-notification',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _isProductNotificationActive.value =
            DynamicConverter.toNullableStringValue(
              response.data?['data']?['type'],
            ) ==
            'activate';
        result.complete(true);
      },
    );

    return result.future;
  }
}
