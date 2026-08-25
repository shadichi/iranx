// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/crypto/crypto.dart';
import '../../models/crypto/crypto_network.dart';
import '../../res/common/universal_converter.dart';
import '../../res/key/all_controllers_key.dart';
import '../http/http_controller.dart';
import '../server_controller.dart';

class CryptoManController {
  //all controllers
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  //all variables
  Crypto? crypto;

  CryptoNetwork? selectedNetwork;

  final RxBool _isCryptoManFailed = false.obs;

  final RxBool _cryptoManLoading = false.obs;

  String? _cryptoManWalletAddress;

  String? _cryptoManMemoTag;

  String _apiMessage = nullString;

  String? get cryptoManWalletAddress => _cryptoManWalletAddress;

  String? get cryptoManMemoTag => _cryptoManMemoTag;

  RxBool get isCryptoManFailed => _isCryptoManFailed;

  RxBool get cryptoManLoading => _cryptoManLoading;

  String get apiMessage => _apiMessage;

  void resetVariables() {
    //crypto related
    crypto == null;
    selectedNetwork == null;

    //address related
    _cryptoManWalletAddress = null;
    _cryptoManMemoTag = null;

    //loading and failed related
    _cryptoManLoading.value = false;
    _isCryptoManFailed.value = false;
  }

  Future<void> getCryptoManWalletAddress() async {
    if (crypto == null ||
        crypto!.cryptoManNetworks.isEmpty ||
        selectedNetwork == null) {
      _cryptoManWalletAddress = null;
      _cryptoManMemoTag = null;
      return;
    }

    _isCryptoManFailed.value = false;

    await _loadCryptoManWallet(
      selectedNetwork: selectedNetwork!.network,
      symbol: crypto!.symbol,
    ).then((value) {
      if (value.$1 != null) {
        //fill address and memo tag
        _cryptoManWalletAddress = value.$1!;
        _cryptoManMemoTag = value.$2;
      } else {
        _isCryptoManFailed.value = true;
      }
    });
  }

  Future<(String?, String?)> _loadCryptoManWallet({
    required String selectedNetwork,
    required String symbol,
  }) async {
    String? address;
    String? memoTag;

    final url =
        '${serverController.server.baseUrl}/crypto/api/v1/address?network=$selectedNetwork&symbol=$symbol';
    await ApiService.instance.request(
      method: HttpMethod.post,
      url: url,
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        //fill upcoming address from the response
        address = DynamicConverter.toNullableStringValue(
          response.data['data']['address'],
        );

        //fill upcoming memoTag from the response
        memoTag = DynamicConverter.toNullableStringValue(
          response.data['data']['comment'],
        );
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return (address, memoTag);
  }
}
