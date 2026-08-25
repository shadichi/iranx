// Dart imports:
import 'dart:async';
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../models/wallet/crypto_withdrawal_fee_detail.dart';
import '../../../res/enum/crypto_wallet_status.dart';
import '../../../res/enum/custom_snackbar_position.dart';
import '../../../widgets/common/snack_bars.dart';
import '../../utils/text_controller.dart';
import '/../controllers/http/http_controller.dart';
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_network.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../models/wallet/pws_status.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/wallet_action_type.dart';
import '/../res/key/all_controllers_key.dart';

class WithdrawDepositController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  String _apiMessage = nullString;

  final RxBool _needMemoTag = false.obs;

  //withdraw related data
  final RxString _receivedQtyAmount = ''.obs;

  final RxString _feeInQty = ''.obs;

  final RxString _feePrice = ''.obs;

  String? _traceCode;

  final RxString _enteredQtyAmount = '0'.obs;

  final RxInt _selectedNetworkIndex = (-1).obs;

  String _cryptoWalletBalance = '0';

  final List<ActiveCustodialWallet> _activeCustodialWallets = [];

  final Rxn<CryptoNetwork?> _selectedCryptoNetwork = Rxn<CryptoNetwork?>(null);

  final TextEditingController _selectedCryptoNameTextEditingController =
      TextEditingController();

  final TextEditingController _amountTextEditingController =
      TextEditingController();

  final TextEditingController _addressTextEditingController =
      TextEditingController();

  final TextEditingController _memoTagTextEditingController =
      TextEditingController();

  String? _cryptoWalletAddress;

  String? _cryptoMemoTag;

  PwsStatus? _cryptoWalletStatus;

  String _tomanWithdrawBillId = nullString;

  CancelToken withdrawInfoCancelToken = CancelToken();

  RxBool get needMemoTag => _needMemoTag;

  String get tomanWithdrawBillId => _tomanWithdrawBillId;

  String get apiMessage => _apiMessage;

  PwsStatus? get cryptoWalletStatus => _cryptoWalletStatus;

  TextEditingController get amountTextEditingController =>
      _amountTextEditingController;

  TextEditingController get addressTextEditingController =>
      _addressTextEditingController;

  TextEditingController get memoTagTextEditingController =>
      _memoTagTextEditingController;

  TextEditingController get selectedCryptoNameTextEditingController =>
      _selectedCryptoNameTextEditingController;

  RxString get enteredQtyAmount => _enteredQtyAmount;

  RxString get receivedQtyAmount => _receivedQtyAmount;

  RxString get feeInQty => _feeInQty;

  RxString get feePrice => _feePrice;

  String? get traceCode => _traceCode;

  String get cryptoWalletBalance => _cryptoWalletBalance;

  List<ActiveCustodialWallet> get activeCustodialWallets =>
      _activeCustodialWallets;

  (RxInt, Rxn<CryptoNetwork?>) get selectedNetwork =>
      (_selectedNetworkIndex, _selectedCryptoNetwork);

  String? get cryptoWalletAddress => _cryptoWalletAddress;

  String? get cryptoMemoTag => _cryptoMemoTag;

  static const int maxNumberOfDecimals = 9;

  void setSelectedNetwork(int index, CryptoNetwork cryptoNetwork) {
    _selectedNetworkIndex.value = index;
    _selectedCryptoNetwork.value = cryptoNetwork;
  }

  //reset all withdraw crypto related vars
  void resetWithdrawValue({bool needResetNetwork = true}) {
    if (needResetNetwork) {
      _selectedNetworkIndex.value = -1;
      _selectedCryptoNetwork.value = null;
    }
    _needMemoTag.value = false;
    _feeInQty.value = '0';
    _feePrice.value = '0';
    _receivedQtyAmount.value = '0';
    _enteredQtyAmount.value = '0';
    _amountTextEditingController.text = '';
    _addressTextEditingController.text = '';
    _memoTagTextEditingController.text = '';
  }

  void resetDepositValue() {
    _selectedNetworkIndex.value = -1;
    _selectedCryptoNetwork.value = null;
    _cryptoMemoTag = null;
    _cryptoWalletAddress = null;
  }

  //get a list of active custodial wallets
  Future<bool> getActiveCustodialWallets(WalletActionType type) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/listActiveCustodialWalletProducts?action=${type.name}',
      onSuccess: (response) {
        //reset all vars
        resetWithdrawValue();
        //clear list
        _activeCustodialWallets.clear();

        for (final walletData in response.data['data']) {
          _activeCustodialWallets.add(
            ActiveCustodialWallet.fromJson(walletData),
          );
        }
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

  //check if withdraw is active for the user
  Future<bool> checkWithdrawActivation(String symbol) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/withdrawalAllow?symbol=$symbol',
      onSuccess: (response) {
        result.complete(response.data['data']['allow']);
        if (response.data['data']['allow'] == false) {
          List<dynamic> errors = response.data['data']['errors'];
          showSnackBar(
            title: 'error'.tr,
            message: errors.first,
            type: SnackBarType.fail,
          );
        }
      },
      onCatchDioException: (error) {
        result.complete(false);
      },
      onCatchException: (error) {
        result.complete(false);
      },
    );
    return result.future;
  }

  //just response only one crypto custodial wallet balance
  Future<bool> getCryptoWalletBalance(String symbol) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.cryptoServerAddress}user/wallet/balance?symbol=$symbol',
      onSuccess: (response) {
        if (response.data['data'] != null) {
          _cryptoWalletBalance = response.data['data']['balance'];
        } else {
          _cryptoWalletBalance = '0';
        }
      },
      onCatchDioException: (error) {
        result.complete(false);
      },
      onCatchException: (error) {
        result.complete(false);
      },
    );
    return result.future;
  }

  void calculateWithdrawPrice({
    required String amountValue,
    required ActiveCustodialWallet wallet,
  }) {
    _enteredQtyAmount.value = amountTextEditingController.text;

    String price = wallet.price.toString();

    String dollarPrice = wallet.dollarPrice.toString();

    String fee = calculateWithdrawWage(
      wallet: wallet,
      enteredQtyValue: DynamicConverter.toNumValue(_enteredQtyAmount.value),
    );

    //calculate wage price in toman
    String wage = TextsController().convertDigitsByLocale(
      ((DynamicConverter.toNumValue(fee)) *
              (DynamicConverter.toNumValue(price)) *
              (DynamicConverter.toNumValue(dollarPrice)))
          .toToman(maxDigits: 0),
    );

    //calculate total amount price in toman
    String amount =
        (((DynamicConverter.toNumValue(amountValue)) -
                (DynamicConverter.toNumValue(fee))))
            .toStringAsFixed(maxNumberOfDecimals);

    //fill price fee and total price
    if (amountValue.isEmpty || price.isEmpty) {
      _receivedQtyAmount.value = '0';
      _feeInQty.value = '0';
      _feePrice.value = '0';
    } else {
      _feeInQty.value = fee;
      _feePrice.value = wage;
      _receivedQtyAmount.value = amount;
    }
  }

  Future<bool> getWalletAddress({
    required String symbol,
    required String selectedNetwork,
    required bool needCreate,
  }) async {
    String queryParameters = '';
    if (!needCreate) {
      queryParameters = '?coin=$symbol&network=$selectedNetwork';
    }

    Completer<bool> result = Completer();

    //reset variables
    _cryptoWalletAddress = null;
    _cryptoMemoTag = null;

    await ApiService.instance.request(
      method: needCreate ? HttpMethod.post : HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.cryptoServerAddress}user/deposit/address$queryParameters',
      data: !needCreate
          ? null
          : HttpController().setBody(
              body: {'coin': symbol, 'network': selectedNetwork},
            ),
      onSuccess: (response) {
        _cryptoWalletAddress = response.data['data']['address'];
        if (response.data['data']['comment'] != null) {
          _cryptoMemoTag = response.data['data']['comment'];
        }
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

  //request of withdraw crypto from Wallet
  //calculate fee, entered qty and the received qty
  //this also send the otp for the user if activated
  Future<bool> withdrawWallet({required ActiveCustodialWallet wallet}) async {
    final result = Completer<bool>();

    String fee = calculateWithdrawWage(
      wallet: wallet,
      enteredQtyValue: DynamicConverter.toNumValue(_enteredQtyAmount.value),
    );

    var body = {
      'symbol': wallet.symbol,
      'network': _selectedCryptoNetwork.value?.network,
      'fee': TextsController().removeTrailingZeros(fee),
      'totalQty': amountTextEditingController.text
          .removeSeRagham()
          .toEnglishDigit(),
      'receivedQty': TextsController().removeTrailingZeros(
        _receivedQtyAmount.value.toEnglishDigit(),
      ),
      'address': addressTextEditingController.text.trim().toEnglishDigit(),
      if (!_needMemoTag.value)
        'comment': memoTagTextEditingController.text.trim().toEnglishDigit(),
    };

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.cryptoServerAddress}user/transfer/withdraw',
      data: HttpController().setBody(body: body),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        //fill trace code
        _traceCode = DynamicConverter.toStringValue(
          response.data['data']['traceCode'],
        );
        result.complete(true);
      },
    );
    return result.future;
  }

  Future<bool> tomanWithdraw({
    required String amount,
    required String bankCardId,
  }) async {
    Completer<bool> result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: HttpController().setBody(
        body: {'amount': amount, 'bank_card_id': bankCardId},
      ),
      url: '${serverController.server.serverAddress}wallet/withdraw',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _apiMessage = response.data['message'];

        _cryptoWalletStatus = PwsStatus(
          pwsStatus: convertStringToCryptoWalletStatus(response.data['status']),
          trackingId: DynamicConverter.toStringValue(
            response.data['data']['tracking_id'],
          ),
          walletAddress: DynamicConverter.toStringValue(
            response.data['data']['wallet_address'],
          ),
        );

        _tomanWithdrawBillId = DynamicConverter.toStringValue(
          response.data['data']['bill_id'],
        );

        result.complete(true);
      },
    );

    return result.future;
  }

  //submit traceCode to get the pwsStatus
  Future<bool> withdrawWalletInfo() async {
    final result = Completer<bool>();

    //return null of no trace code is there
    if (_traceCode == null) {
      result.complete(false);
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      cancelToken: withdrawInfoCancelToken,
      url:
          '${serverController.server.cryptoServerAddress}user/transfer/withdraw/info?trace_code=$_traceCode',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        //fill cryptoWalletStatus with PWSData
        _cryptoWalletStatus = PwsStatus.fromJson(
          response.data['data']['pwsData'],
        );
        result.complete(true);
      },
    );
    return result.future;
  }

  (num, num) findSelectedNetworkMinMaxWithdraw({
    required ActiveCustodialWallet? selectedCustodialWallet,
  }) {
    if (selectedCustodialWallet == null || selectedNetwork.$1.value == -1) {
      return (0, 0);
    }

    num networkMin = selectedCustodialWallet.withdrawal.min ?? 0;

    num networkMax = selectedCustodialWallet.withdrawal.max ?? 0;

    num cryptoMin = selectedCustodialWallet.withdrawal.min ?? 0;

    num cryptoMax = selectedCustodialWallet.withdrawal.max ?? 0;

    String withdrawFee = calculateWithdrawWage(
      wallet: selectedCustodialWallet,
      enteredQtyValue: DynamicConverter.toNumValue(_enteredQtyAmount.value),
    );
    final finalMin =
        min(networkMin, cryptoMin) + (DynamicConverter.toNumValue(withdrawFee));
    final finalMax =
        min(networkMax, cryptoMax) - (DynamicConverter.toNumValue(withdrawFee));

    return (finalMin, finalMax);
  }

  //calculate withdraw wage
  // first look for  cryptoWithdrawalFeeDetails in ActiveCustodialWallet
  //if not null or empty, return the fee
  //else calculate based on range conditions in the CryptoWithdrawalFeeDetails

  String calculateWithdrawWage({
    required ActiveCustodialWallet wallet,
    required num enteredQtyValue,
  }) {
    final num? fee = wallet.withdrawal.fee;

    final List<CryptoWithDrawalFeeDetail> cryptoWithdrawalFeeDetails =
        wallet.withdrawal.cryptoWithdrawalFeeDetails;

    //if cryptoWithdrawalFeeDetails not provided, return fee
    if (cryptoWithdrawalFeeDetails.isEmpty) {
      return DynamicConverter.toStringValue(fee);
    }

    final String? networkName = _selectedCryptoNetwork.value?.network;

    num fixedWage = 0;
    num percentWage = 0;

    //else calculate based on range conditions in the CryptoWithdrawalFeeDetails
    for (final feeDetail in cryptoWithdrawalFeeDetails) {
      if (feeDetail.label == networkName) {
        for (var condition in feeDetail.conditions) {
          if (enteredQtyValue >= condition.from &&
              enteredQtyValue < condition.to) {
            fixedWage += condition.fixValue;
            percentWage += (condition.percentValue / 100) * enteredQtyValue;
          }
        }
      }
    }

    return DynamicConverter.toStringValue(fixedWage + percentWage);
  }
}
