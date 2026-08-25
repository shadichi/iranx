// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

// Project imports:
import '../../models/crypto/default_network.dart';
import '../../models/wallet/pws_status.dart';
import '../http/http_controller.dart';
import '../purchase/default_purchase_controller.dart';
import '../server_controller.dart';
import '/../global_configs.dart';
import '/../models/create_order/buy_crypto_operation.dart';
import '/../models/create_order/deposit_address.dart';
import '/../models/create_order/operation_info.dart';
import '/../models/create_order/save_order.dart';
import '/../models/create_order/save_order_response.dart';
import '/../models/create_order/sell_crypto_operation.dart';
import '/../models/crypto/crypto.dart';
import '/../models/crypto/request_for_price.dart';
import '/../res/common/universal_converter.dart';
import '/../res/crypto_module.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';

//TODO: fix dio in api_sentinel and remove dio import
// ignore: depend_on_referenced_packages

const String usdtSymbol = 'USDT';

class TradeController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  DefaultPurchaseController defaultPurchaseController = Get.put(
    DefaultPurchaseController(),
    tag: AllControllersKey.defaultPurchaseControllerKey,
  );

  static int cryptoPollingDelayInSeconds = 120;

  String _defaultCrypto = usdtSymbol;

  int defaultNumberOfAllowedDecimalDigits = 6;

  String get defaultCrypto => _defaultCrypto;

  num _operationId = 0;

  String? _traceCode;

  PwsStatus? _custodialWalletStatus;

  DepositAddressResponse? _depositAddressResponse;

  SaveOrderResponse? _saveOrderResponse;

  OperationInfo? _operationInfoDetails;

  String _apiMessage = nullString;

  DefaultNetwork? _defaultNetwork;

  CancelToken sellInfoCancelToken = CancelToken();

  DefaultNetwork? get defaultNetwork => _defaultNetwork;

  String get apiMessage => _apiMessage;

  num get operationId => _operationId;

  String? get traceCode => _traceCode;

  PwsStatus? get custodialWalletStatus => _custodialWalletStatus;

  DepositAddressResponse? get depositAddressResponse => _depositAddressResponse;

  SaveOrderResponse? get saveOrderResponse => _saveOrderResponse;

  OperationInfo? get operationInfoDetails => _operationInfoDetails;

  Future<Crypto?> getDefaultCrypto() async {
    Crypto? crypto;

    await ApiService.instance.request(
      method: HttpMethod.get,
      url:
          '${serverController.server.serverAddressWithoutV}public/modules/crypto/v1/client/getDefaultExchangeCurrency',
      onCatchDioException: (error) {
        _defaultCrypto = usdtSymbol;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _defaultCrypto = usdtSymbol;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) {
        crypto = Crypto.fromJson(response.data['data']);
        _defaultCrypto = DynamicConverter.toStringValue(
          response.data['data']['symbol'],
        );
      },
    );

    return crypto;
  }

  Future<Crypto?> getCryptoDetails({required String symbol}) async {
    final url =
        '${serverController.server.serverAddressWithoutV}public/modules/crypto/v1/client/getBySymbol/$symbol';

    Crypto? crypto;

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: url,
      onSuccess: (response) {
        crypto = Crypto.fromJson(response.data['data']);
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return crypto;
  }

  //get amount from entered crypto or vise verse when order_book is true
  Future<(bool, String?, String?)> getAmountOrCrypto({
    required RequestForPrice requestForPrice,
  }) async {
    final result = Completer<(bool, String?, String?)>();

    //sell is for buy from customer and buy is for sell to customer
    String type = requestForPrice.orderType == OrderType.sellToIranicard
        ? 'sell'
        : 'buy';

    String mainUrlDestination = requestForPrice.isQtyToAmount
        ? 'getAmountUSDT'
        : 'getQtyCurrency';
    String mainUrlAmountName = requestForPrice.isQtyToAmount ? 'qty' : 'amount';
    String mainUrlAmount =
        (requestForPrice.isQtyToAmount
            ? requestForPrice.qtyAmount
            : requestForPrice.priceAmount) ??
        '';

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressWithoutV}app/modules/crypto/v1/client/$mainUrlDestination?network=${requestForPrice.selectedNetwork}&currency=${requestForPrice.selectedCurrency}&$mainUrlAmountName=$mainUrlAmount&type=$type',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete((false, null, null));
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete((false, null, null));
      },
      onSuccess: (response) {
        result.complete((
          true,
          requestForPrice.isQtyToAmount
              ? response.data['data']['amount'].toString()
              : response.data['data']['qty'].toString(),
          response.data['data']['last_price'].toString(),
        ));
      },
    );
    return result.future;
  }

  //Buy crypto from iranicard - sell to customer process
  //Response operation id and use it in next request `operationInfo`
  Future<bool> createBuyCryptoOperation(BuyCryptoOperation params) async {
    bool result = false;

    final baseUrl =
        '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/createOperationWithdraw';

    //add query parameters to url from BuyCryptoOperation model
    final uri = Uri.parse(
      baseUrl,
    ).replace(queryParameters: params.toQueryParams());

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: uri.toString(),
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _operationId = DynamicConverter.toNumValue(
          response.data['data']['operation_id'],
        );
        result = true;
      },
    );

    return result;
  }

  //This api create `operationInfoDetails`
  //And use this response in next api `saveOrder`
  Future<bool> operationInfo(num operationId) async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/infoOperation/$operationId',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _operationInfoDetails = OperationInfo.fromJson(response.data['data']);
        result = true;
      },
    );

    return result;
  }

  //The final in `save order`
  //create final order for buy crypto from iranicard
  Future<bool> saveOrder({
    required SaveOrder bodyData,
    required OrderType orderType,
  }) async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressWithoutV}modules/${CryptoModule.crypto.slug}/v1/client/saveOrder',
      data: HttpController().setBody(
        body: orderType == OrderType.buyFromIranicard
            ? bodyData.toBuyMap()
            : bodyData.toSellMap(),
      ),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _saveOrderResponse = SaveOrderResponse.fromJson(response.data['data']);
        result = true;
      },
    );

    return result;
  }

  //Sell crypto to iranicard - buy from customer process
  //Response operation id and use it in next request `getDepositAddress`
  Future<bool> createSellCryptoOperation(SellCryptoOperation bodyData) async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.post,
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/createOperationDeposit',
      headers: HttpController().getHeader(),
      data: bodyData.toJson(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _operationId = response.data['data']['operation_id'];
        result = true;
      },
    );

    return result;
  }

  //get deposit address to show user qr code
  Future<bool> getDepositAddress(DepositAddress params) async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/getDepositAddress/$_operationId?network=${params.network}&symbol=${params.symbol}&qty=${params.quantity}&network_name=${params.networkName}',
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _depositAddressResponse = DepositAddressResponse.fromJson(
          response.data['data'],
        );
        result = true;
      },
    );

    return result;
  }

  //create a sell transfer request when wallet is custodial
  Future<bool> createSellWithCustodialWallet(
    SellCryptoOperation bodyData,
  ) async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: bodyData.toCustodialJson(),
      url: '${serverController.server.cryptoServerAddress}user/transfer/sell',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _traceCode = DynamicConverter.toStringValue(
          response.data['data']['traceCode'],
        );
        result = true;
      },
    );
    return result;
  }

  // get information of sell transfer when wallet is custodial
  Future<bool> getSellCustodialWalletInfo() async {
    bool result = false;
    await ApiService.instance.request(
      method: HttpMethod.get,
      cancelToken: sellInfoCancelToken,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.cryptoServerAddress}user/transfer/sell/info?trace_code=$_traceCode',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        //fill custodialWalletStatus with PWSData
        _custodialWalletStatus = response.data['data'] == null
            ? null
            : PwsStatus.fromJson(response.data['data']['pwsData']);
        result = true;
      },
    );
    return result;
  }

  Future<void> getDefaultNetwork(String symbol) async {
    //remove default network
    _defaultNetwork = null;

    await ApiService.instance.request(
      method: HttpMethod.get,
      url:
          '${serverController.server.cryptoServerAddress}user/currency/$symbol/default-network',
      onCatchDioException: (error) {
        //do nothing return null
        return;
      },
      onCatchException: (error) {
        //do nothing return null
        return;
      },
      onSuccess: (response) {
        _defaultNetwork = DefaultNetwork.fromJson(response.data['data']);
      },
    );
  }
}
