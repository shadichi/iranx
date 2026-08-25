// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../http/http_controller.dart';
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../models/received_factor.dart';
import '/../res/common/pagination_helpers.dart';
import '/../res/crypto_module.dart';
import '/../res/key/all_controllers_key.dart';

class ReceivedFactorsController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = nullString;

  String get apiMessage => _apiMessage;

  static const _pageSize = defaultPaginationPageSize;

  late final PagingController<int, ReceivedFactor> pagingController =
      createIntPagingController(
        pageSize: _pageSize,
        fetchPage: _getReceivedFactors,
      );

  void dispose() {
    pagingController.dispose();
  }

  Future<List<ReceivedFactor>> _getReceivedFactors(int pageKey, _) async {
    final completer = Completer<List<ReceivedFactor>>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}factors?page=$pageKey&module=${CryptoModule.crypto.slug}',
      onSuccess: (response) {
        final receivedFactors = <ReceivedFactor>[];
        for (var factor in response.data['data']) {
          if (factor['module'] == CryptoModule.crypto.slug) {
            receivedFactors.add(ReceivedFactor.fromJson(factor));
          }
        }
        completer.complete(receivedFactors);
      },
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        completer.completeError(e);
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        completer.completeError(e);
      },
    );

    return completer.future;
  }

  Future<ReceivedFactor?> getReceivedFactorDetails(String factorId) async {
    final Completer<ReceivedFactor?> result = Completer();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}factors/manual-factor/$factorId',
      onSuccess: (response) {
        result.complete(ReceivedFactor.fromJson(response.data['data']));
      },
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result.complete(null);
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result.complete(null);
      },
    );

    return result.future;
  }
}
