// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../models/purchase/gateway.dart';
import '/../res/key/all_controllers_key.dart';
import 'http/http_controller.dart';

class GatewayController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );
  String _apiMessage = nullString;

  String get apiMessage => _apiMessage;

  final RxList<Gateway> _gateways = <Gateway>[].obs;

  RxList<Gateway> get gateways => _gateways;

  final RxInt _selectedGatewayIndex = (-1).obs;

  RxInt get selectedGatewayIndex => _selectedGatewayIndex;

  void setSelectedGatewayIndex(int value) =>
      _selectedGatewayIndex.value = value;

  Gateway? get getSelectedGateway =>
      selectedGatewayIndex < 0 ? null : _gateways[selectedGatewayIndex.value];

  /// Gets the list of active gateways based on type and module slug
  ///
  /// [type] is the type of gateway to filter by
  /// [moduleSlug] is the slug of the module to filter by
  ///
  /// Returns a list of active gateways or null if there is an error
  Future<bool> getGateways({String? type, String? moduleSlug}) async {
    final Completer<bool> result = Completer<bool>();
    final queryParams = <String, dynamic>{
      //'prefix': 'com-iex_zibal',
      'prefix': 'com',
      'type': ?type,
      'module': ?moduleSlug,
    };

    final url = Uri.parse(
      serverController.server.serverAddress,
    ).resolve('gateways/').replace(queryParameters: queryParams);

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: url.toString(),
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        _gateways.clear();
        for (var gateway in response.data['data']['data']) {
          if (gateway['is_active'] == 1) {
            _gateways.add(Gateway.fromJson(gateway));
          }
        }

        //set default gateway as selected
        _selectedGatewayIndex.value =
            _gateways.indexWhere((gateway) => gateway.isDefault) == -1
            ? 0
            : _gateways.indexWhere((gateway) => gateway.isDefault);

        //fill the list of all gateways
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
