// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../res/crypto_module.dart';
import '../http/http_controller.dart';
import '../server_controller.dart';
import '/../models/profile/order/order.dart';
import '/../models/profile/order/order_item.dart';
import '/../res/common/pagination_helpers.dart';
import '/../res/key/all_controllers_key.dart';
import '/global_configs.dart';

class OrderController extends GetxController {
  static const _pageSize = defaultPaginationPageSize;

  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = nullString;

  String get apiMessage => _apiMessage;

  late final PagingController<int, OrderItem> ordersPagingController =
      createIntPagingController(pageSize: _pageSize, fetchPage: _getOrders);

  Future<List<OrderItem>> _getOrders(int pageKey, _) async {
    final completer = Completer<List<OrderItem>>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}orders?page=$pageKey&module=${CryptoModule.crypto.slug}',
      onSuccess: (response) {
        final orderItems = <OrderItem>[];
        for (var order in response.data['data']) {
          orderItems.add(OrderItem.fromJson(order));
        }
        completer.complete(orderItems);
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
    );

    return completer.future;
  }

  @override
  void onClose() {
    ordersPagingController.dispose();
    super.onClose();
  }

  //fetch order details using orderID
  Future<Order?> getOrderDetails(String orderId) async {
    Completer<Order?> result = Completer();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}show-order/$orderId',
      onSuccess: (response) {
        result.complete(Order.fromJson(response.data['data']));
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(null);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(null);
      },
    );

    return result.future;
  }

  // cancel order request when order is refundable
  Future<bool> cancelOrder(String orderId) async {
    bool result = false;
    final url =
        '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/refundCryptoBuyOrder';

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: HttpController().setBody(body: {'id': orderId}),
      url: url,
      onSuccess: (response) {
        result = true;
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
    );

    return result;
  }

  // submit score or skipped for user latest completed order
  Future<bool> submitRecentCompletedOrderScore({
    required String orderId,
    required String score,
    required Map<String, String> reasons,
  }) async {
    final Completer<bool> result = Completer();

    await ApiService.instance.request(
      method: HttpMethod.put,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}recent-completed-order/$orderId/score',
      data: HttpController().setBody(
        body: {'nps_score': score, 'nps_message': reasons},
      ),
      onSuccess: (response) {
        _apiMessage = response.data['data'];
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
}
