// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../models/add_new_wallet.dart';
import '../../http/http_controller.dart';
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_wallet.dart';
import '/../res/key/all_controllers_key.dart';

class CryptoWalletController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  final RxInt _selectedNetworkIndex = (-1).obs;

  RxInt get selectedNetworkIndex => _selectedNetworkIndex;

  String _apiMessage = nullString;

  String get apiMessage => _apiMessage;

  Future<List<CryptoWallet>?> getCryptoWallets({
    String? network,
    String? symbol,
  }) async {
    String urlAddress = '';
    List<CryptoWallet>? result;

    if (network == null || symbol == null) {
      urlAddress =
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/getAllWallets';
    } else {
      urlAddress =
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/getWallets/?network=$network&symbol=$symbol';
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: urlAddress,
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        final wallets = (response.data['data'] as List)
            .map((wallet) => CryptoWallet.fromJson(wallet))
            .toList();

        result = wallets;
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return result;
  }

  Future<bool> addNewWallet({required AddNewWallet walletData}) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: walletData.toJson(),
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/saveWallet/',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        result.complete(true);
      },
    );
    return result.future;
  }

  Future<bool> deleteWallet({required String walletId}) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.delete,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/deleteWallet/$walletId',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        result.complete(true);
      },
    );

    return result.future;
  }
}
