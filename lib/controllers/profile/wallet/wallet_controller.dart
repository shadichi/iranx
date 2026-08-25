// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../../models/wallet/charge_wallet_params.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/gateway_controller.dart';
import '/../controllers/http/http_controller.dart';
import '/../controllers/server_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/purchase/payment_status_factor.dart';
import '/../models/purchase/payment_wage.dart';
import '/../models/wallet/deposit_info.dart';
import '/../models/wallet/deposit_wallet_charge.dart';
import '/../models/wallet/deposit_without_id.dart';
import '/../models/wallet/payment_method.dart';
import '/../models/wallet/transaction/wallet_transaction.dart';
import '/../models/wallet/wallet_currency.dart';
import '/../models/wallet/wallet_details.dart';
import '/../res/common/pagination_helpers.dart';
import '/../res/common/universal_converter.dart';
import '/../res/crypto_module.dart';
import '/../res/enum/charge_wallet_type.dart';
import '/../res/key/all_controllers_key.dart';

class WalletController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  String _apiMessage = nullString;

  static String rialSymbol = 'IRR';

  static String walletSlug = 'Wallet';

  String _payUrl = nullString;

  bool _hasRialWallet = false;

  bool _hasCryptoWallet = false;

  final RxBool _isUpByMillions = false.obs;

  final RxBool _isWalletFailed = false.obs;

  final RxBool _isWalletLoading = false.obs;

  GatewayController? _gatewayController;

  num _maxPaymentByGateway = 25000000;

  final RxString _walletTotalBalance = '0'.obs;

  final RxString _rialWalletBalance = '0'.obs;

  final List<PaymentMethod> _paymentMethods = [];

  List<WalletTransaction> _walletTransaction = [];

  static const _pageSize = defaultPaginationPageSize;

  String? _transactionsPagingSymbol;
  bool _transactionsPagingIsRial = false;

  late final PagingController<int, WalletTransaction>
  walletTransactionsPagingController = createIntPagingController(
    pageSize: _pageSize,
    fetchPage: _getWalletTransactions,
  );

  final RxList<WalletDetails> _walletDetails = <WalletDetails>[].obs;

  final RxList<WalletDetails> _selectedWalletDetails = <WalletDetails>[].obs;

  final List<WalletDetails> _cryptoWalletsDetails = [];

  final List<WalletCurrency> _rialCurrencies = [];

  final List<WalletCurrency> _cryptoCurrencies = [];

  DepositWalletCharge? _depositWalletCharge;

  DepositInfo? _depositInfo;

  final RxNum _shortageWalletBalance = RxNum(0);

  // Completer to act as a mutex
  Completer<void>? _fetchingWalletCompleter;

  final RxList<TextEditingController> _traceIdController =
      <TextEditingController>[].obs;

  // all getter
  RxBool get isWalletLoading => _isWalletLoading;

  RxBool get isWalletFailed => _isWalletFailed;

  List<WalletTransaction> get walletTransaction => _walletTransaction;

  DepositWalletCharge? get depositWalletCharge => _depositWalletCharge;

  DepositInfo? get depositInfo => _depositInfo;

  List<PaymentMethod> get paymentMethods => _paymentMethods;

  RxNum get shortageWalletBalance => _shortageWalletBalance;

  void setShortageWalletBalance(num value) =>
      _shortageWalletBalance.value = value;

  num get maxPaymentByGateway => _maxPaymentByGateway;

  num get maxPaymentByGatewayInToman {
    final tomanEquivalent = _maxPaymentByGateway.toToman();

    return DynamicConverter.toNullableNumValue(tomanEquivalent) ??
        (_maxPaymentByGateway / 10);
  }

  bool get hasRialWallet => _hasRialWallet;

  RxBool get isUpByMillions => _isUpByMillions;

  GatewayController? get gatewayController => _gatewayController;

  String get apiMessage => _apiMessage;

  String get payUrl => _payUrl;

  bool get hasCryptoWallet => _hasCryptoWallet;

  List<WalletDetails> get walletDetails => _walletDetails;

  List<WalletDetails> get selectedWalletDetails => _selectedWalletDetails;

  List<WalletCurrency> get rialCurrencies => _rialCurrencies;

  RxString get walletTotalBalance => _walletTotalBalance;

  RxString get rialWalletBalance => _rialWalletBalance;

  List<WalletDetails> get cryptoWalletsDetails => _cryptoWalletsDetails;

  RxList<TextEditingController> get traceIdController => _traceIdController;

  void setIsUpByMillions(bool value) => _isUpByMillions.value = value;

  GatewayController? setGatewayController(GatewayController? controller) =>
      _gatewayController = controller;

  void resetChargeValue() {
    _isUpByMillions.value = false;
  }

  // Checks if the user has an enabled wallet.
  ///
  /// This method determines whether the user has a Rial wallet and a crypto wallet
  /// by checking the user's authentication status. If the user is authenticated,
  /// it sets `_hasRialWallet` to true if the user has a Rial wallet. It also checks
  /// the user's access list for an active status related to transferring to a custodial wallet and sets `_hasCryptoWallet` accordingly.
  ///
  /// If the authentication status is null, the method returns immediately
  /// and does not update the wallet-related flags.
  Future<void> isWalletEnable() async {
    if (authOController.authOStatus == null) {
      await authOController.getAuthOStatusRelatedVars();
    }

    _hasRialWallet = authOController.authOStatus?.hasWallet ?? false;

    _hasCryptoWallet =
        authOController.authOStatus?.autoStatusAccessList
            ?.firstWhereOrNull(
              (item) => item.slug == 'transfer_to_custodial_wallet',
            )
            ?.isActive ??
        false;
  }

  /// Gets the user's wallet details, including both Rial and crypto wallets.
  ///
  /// This method fetches the user's Rial and crypto wallets, and then calls
  /// [getCryptoWalletDetails] and [getRialWalletDetails] to get the details of
  /// each wallet. The details are then merged and stored in [_walletDetails].
  /// Finally, [balanceCalculator] is called to calculate the total balance.
  ///
  /// If the method fails to fetch the wallet details, it sets the balance to 0
  /// and returns false. Otherwise, it returns true.
  /// [isFromWallet] is a boolean that determines whether the method is called from wallet body or not
  /// set it to false when come from transactions screen
  Future<bool> getWalletDetails({bool isFromWallet = true}) async {
    // If the function is already running, wait for it to finish
    if (_fetchingWalletCompleter != null) {
      await _fetchingWalletCompleter!.future;
      return true;
    }

    // Create a new completer to track the current execution
    _fetchingWalletCompleter = Completer<void>();

    final result = Completer<bool>();

    isFromWallet ? _walletDetails.clear() : _selectedWalletDetails.clear();

    List<WalletDetails> rialWalletsDetails = [];
    List<WalletDetails> cryptoWalletsDetails = [];

    try {
      // Get Rial currency
      await getRialCurrency().then((value) {
        if (value) rialWalletsDetails = getRialWalletDetails(_rialCurrencies);
      });

      // Get Crypto currency
      await _getCryptoCurrency().then((isSuccess) async {
        if (isSuccess) {
          await getCryptoWalletDetails(_cryptoCurrencies).then((value) {
            cryptoWalletsDetails = _cryptoWalletsDetails;
          });
        }
      });

      // Combine Rial and Crypto wallet details
      isFromWallet
          ? _walletDetails.value = rialWalletsDetails + cryptoWalletsDetails
          : _selectedWalletDetails.value =
                rialWalletsDetails + cryptoWalletsDetails;

      // Calculate total balance
      await balanceCalculator();

      // Return true as the final result of the function
      result.complete(true);
    } catch (e) {
      // Handle errors
      result.completeError(e);
    } finally {
      // Complete the completer and reset it
      _fetchingWalletCompleter?.complete();
      _fetchingWalletCompleter = null;
    }

    return result.future;
  }

  List<WalletDetails> getRialWalletDetails(
    List<WalletCurrency> walletCurrencies,
  ) {
    List<WalletDetails> list = [];

    for (var walletCurrency in walletCurrencies) {
      Map<String, dynamic> details = {
        'address': walletCurrency.address,
        'name': 'toman',
        'fa_name': 'toman'.tr,
        'symbol': walletCurrency.symbol,
        'qty': nullString,
        'dollar_price': 0,
        'logo': nullString,
        'price': walletCurrency.price,
        'deposit': null,
        'withdrawal': null,
      };
      list.add(WalletDetails.fromJson(details));
    }

    return list;
  }

  Future<bool> getRialCurrency() async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(needAuth: true),
      url: '${serverController.server.serverAddress}show-wallet-balance',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _rialCurrencies.clear();
        //if the results are empty, add one rial to wallet currencies
        if (response.data['data'] is! List || response.data['data'].isEmpty) {
          _rialCurrencies.add(
            WalletCurrency(price: 0, symbol: rialSymbol, address: nullString),
          );
        } else {
          for (var wallet in response.data['data']) {
            _rialCurrencies.add(WalletCurrency.fromJson(wallet));
          }
          return result.complete(true);
        }
        result.complete(true);
      },
    );
    return result.future;
  }

  Future<bool> _getCryptoCurrency() async {
    final result = Completer<bool>();

    if (!_hasCryptoWallet) return false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.cryptoServerAddress}user/wallet/balance/list',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _cryptoCurrencies.clear();
        for (var wallet in response.data['data']) {
          _cryptoCurrencies.add(WalletCurrency.fromJson(wallet));
        }
        result.complete(true);
      },
    );
    return result.future;
  }

  Future<List<WalletDetails>> getCryptoWalletDetails(
    List<WalletCurrency> cryptoCurrencies,
  ) async {
    String query = '';
    for (int i = 0; i < cryptoCurrencies.length; i++) {
      if (i != 0) {
        query += '&';
      }
      query +=
          '$i[qty]=${cryptoCurrencies[i].price}&$i[symbol]=${cryptoCurrencies[i].symbol}';
    }

    _cryptoWalletsDetails.clear();

    final url =
        '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/walletBalance?$query';

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: url,
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        for (int i = 0; i < response.data['data'].length; i++) {
          var wallet = response.data['data'][i];
          //fill address from the item index
          wallet['address'] = cryptoCurrencies[i].address;
          _cryptoWalletsDetails.add(WalletDetails.fromJson(wallet));
        }
      },
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
      },
    );

    return _cryptoWalletsDetails;
  }

  //get wallet transaction by its id
  Future<bool> getWalletTransactionDetails(String id) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}show-user-wallet-transactions/$id',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _depositWalletCharge = DepositWalletCharge.fromJson(
          response.data['data'],
        );

        result.complete(true);
      },
    );
    return result.future;
  }

  void configureWalletTransactionsPaging({
    required bool isRial,
    required String? symbol,
  }) {
    final changed =
        _transactionsPagingSymbol != symbol ||
        _transactionsPagingIsRial != isRial;
    _transactionsPagingSymbol = symbol;
    _transactionsPagingIsRial = isRial;

    if (changed) walletTransactionsPagingController.refresh();
  }

  Future<List<WalletTransaction>> _getWalletTransactions(int pageKey, _) async {
    final completer = Completer<List<WalletTransaction>>();
    final isRial = _transactionsPagingIsRial;
    final symbol = _transactionsPagingSymbol;

    var queryParameters = 'page=$pageKey';
    if (!isRial) {
      queryParameters += '&symbol=$symbol';
    }

    final String url;
    if (isRial) {
      url =
          '${serverController.server.serverAddress}show-user-wallet-transactions?$queryParameters&module=${CryptoModule.crypto.slug}';
    } else {
      url =
          '${serverController.server.cryptoServerAddress}user/transfer/history?$queryParameters';
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: url,
      onSuccess: (response) {
        final items = <WalletTransaction>[];

        for (var walletTransaction in response.data['data'] as List? ?? []) {
          if (isRial) walletTransaction['symbol'] = rialSymbol;
          items.add(WalletTransaction.fromJson(walletTransaction));
        }

        _walletTransaction
          ..clear()
          ..addAll(items);

        completer.complete(items);
      },
      onCatchDioException: (error) {
        _walletTransaction = [];
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onCatchException: (error) {
        _walletTransaction = [];
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
    );

    return completer.future;
  }

  Future<void> balanceCalculator() async {
    num balance = 0;
    //reset balance
    _walletTotalBalance.value = '0';
    _rialWalletBalance.value = '0';

    //add each wallet details price together
    for (var wallet in _walletDetails) {
      balance += wallet.price;
    }

    //update total wallet balance
    _walletTotalBalance.value = balance.toString();

    //update toman wallet balance
    _rialWalletBalance.value =
        (_walletDetails
                    .firstWhereOrNull(
                      (item) => item.symbol == WalletController.rialSymbol,
                    )
                    ?.price ??
                0)
            .toString();
  }

  Future<bool> depositChargeWallet({
    required String bankId,
    required int amount,
  }) async {
    //reset deposit wallet charge and deposit info
    _depositWalletCharge = null;

    String rialValue = amount.toString().toRial();

    final result = Completer<bool>();

    //send refresh token request with extracted user refresh token
    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: {
        'bank_doc_id': bankId,
        'amount': DynamicConverter.toNumValue(rialValue).toInt(),
      },
      url: '${serverController.server.serverAddress}deposit-wallet-charge',
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) async {
        _depositWalletCharge = DepositWalletCharge.fromJson(
          response.data['data'],
        );

        result.complete(true);
      },
    );

    return result.future;
  }

  //get gateway wage for charge wallet
  Future<PaymentWage?> getGatewayWage() async {
    PaymentWage? paymentWage;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}show-config-pay-wage',
      onSuccess: (response) {
        paymentWage = PaymentWage.fromJson(response.data['data']);
      },
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
      },
    );

    return paymentWage;
  }

  // charge user wallet
  Future<bool> chargeWallet({required ChargeWalletParams params}) async {
    Completer<bool> result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}charge',
      data: HttpController().setBody(
        body: {
          'gateway': params.gateway,
          'card_number': params.cardNumber,
          'amount': params.amount,
          'targetUrl': params.targetUrlAfterPayment,
        },
      ),
      onSuccess: (response) {
        _payUrl = response.data['data'];
        result.complete(true);
      },
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result.complete(false);
      },
    );

    return result.future;
  }

  Future<WalletChargePaymentStatus?> getWalletChargePaymentStatus(
    String factorId,
  ) async {
    WalletChargePaymentStatus? result;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}factors/$factorId',
      onSuccess: (response) {
        result = WalletChargePaymentStatus.fromJson(response.data['data']);
      },
      onCatchDioException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result = null;
      },
      onCatchException: (e) {
        _apiMessage = handleErrorMessage(e, key: errorMessageKey);
        result = null;
      },
    );

    return result;
  }

  Future<bool> getPalizBankInfo() async {
    _depositInfo = null;

    Completer<bool> result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}bank-info',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _depositInfo = DepositInfo.fromJson(
          response.data['data']['deposit_info'],
        );

        result.complete(true);
      },
    );

    return result.future;
  }

  //request for charge_with_id wallet without id
  Future<bool> chargeWithoutId({required DepositWithoutId bodyData}) async {
    Completer<bool> result = Completer<bool>();

    var body = HttpController().setBody(
      body: {
        'trace_id': bodyData.traceId,
        'media_ids': bodyData.mediaId,
        'amount': bodyData.amount,
        'type': ChargeWalletType.without_payment_id.name,
      },
    );

    await ApiService.instance.request(
      method: HttpMethod.put,
      data: body,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}send-deposit-without-pay-id-wallet-charge-info',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _apiMessage = response.data['data'];
        result.complete(true);
      },
    );

    return result.future;
  }

  Future<bool> getPaymentMethods({bool needForceUpdate = false}) async {
    bool result = false;

    if (_paymentMethods.isNotEmpty && !needForceUpdate) {
      return true;
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}payment-methods',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _paymentMethods.clear();

        for (var item in response.data['data']) {
          _paymentMethods.add(PaymentMethod.fromJson(item));
        }

        _maxPaymentByGateway = _paymentMethods
            .firstWhere(
              (PaymentMethod item) => item.slug == ChargeWalletType.online,
            )
            .maximumAmount;

        result = true;
      },
    );

    return result;
  }

  @override
  void onClose() {
    walletTransactionsPagingController.dispose();
    super.onClose();
  }
}
