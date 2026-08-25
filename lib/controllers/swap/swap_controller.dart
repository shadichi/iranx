// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/swap/swap_currency.dart';
import '../../models/swap/swap_data.dart';
import '../../models/swap/swap_history.dart';
import '../../models/swap/swap_info.dart';
import '../../models/wallet/wallet_details.dart';
import '../../res/common/pagination_helpers.dart';
import '../../res/common/universal_converter.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/snack_bars.dart';
import '../http/http_controller.dart';
import '../profile/wallet/wallet_controller.dart';
import '../server_controller.dart';
import '../utils/text_controller.dart';

class SwapController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  WalletController walletController = Get.find<WalletController>(
    tag: AllControllersKey.walletControllerKey,
  );

  // All variables
  final int maxSwapHistoryLength = 5;

  static const int maxDigitsAfterDot = 5;

  static const int defaultTimerInSeconds = 30;

  String defaultSourceCurrency = 'USDT';

  PagingController<int, SwapHistory>? swapHistoryLastOrdersPagingController;

  PagingController<int, SwapHistory> createSwapHistoryPagingController({
    int? pageLimit,
  }) {
    return createIntPagingController(
      isSinglePage: pageLimit != null,
      pageSize: pageLimit ?? defaultPaginationPageSize,
      fetchPage: (pageKey, controller) =>
          _getSwapHistory(pageKey, pageLimit: pageLimit),
    );
  }

  String _apiMessage = nullString;

  Rx<SwapCurrency?> selectedSourceCurrency = Rx<SwapCurrency?>(null);

  Rx<SwapCurrency?> selectedDestinationCurrency = Rx<SwapCurrency?>(null);

  Rx<WalletDetails?> selectedSourceWallet = Rx<WalletDetails?>(null);

  List<SwapCurrency> _sourceCurrencies = [];

  List<SwapCurrency> _destinationCurrencies = [];

  Timer? _timer;

  num? _targetCalculationAmount;

  bool? _isSourceToDest;

  final RxInt _counter = defaultTimerInSeconds.obs;

  final RxBool _isSwapLoading = false.obs;

  SwapInfo? _swapInfo;

  final RxBool _isButtonUpdating = false.obs;

  final RxBool _isTransferring = false.obs;

  final Rxn<SwapData> _swapData = Rxn<SwapData>();

  final RxBool _isReversingCurrencies = false.obs;

  final RxBool _enterAmountIsLessThanMinAmount = false.obs;

  final RxBool _enterAmountIsMoreThanMaxAmount = false.obs;

  // TextField Controllers
  final TextEditingController _sourceAmountController = TextEditingController();
  final TextEditingController _destinationAmountController =
      TextEditingController();

  String get apiMessage => _apiMessage;

  List<SwapCurrency> get destinationCurrencies => _destinationCurrencies;

  List<SwapCurrency> get sourceCurrencies => _sourceCurrencies;

  TextEditingController get sourceAmountController => _sourceAmountController;

  TextEditingController get destinationAmountController =>
      _destinationAmountController;

  Rxn<SwapData> get swapData => _swapData;

  RxBool get isSwapLoading => _isSwapLoading;

  SwapInfo? get swapInfo => _swapInfo;

  Timer? get timer => _timer;

  RxInt get counter => _counter;

  RxBool get isButtonUpdating => _isButtonUpdating;

  RxBool get isTransferring => _isTransferring;

  bool? get isSourceToDest => _isSourceToDest;

  RxBool get isReversingCurrencies => _isReversingCurrencies;

  RxBool get enterAmountIsLessThanMinAmount => _enterAmountIsLessThanMinAmount;

  RxBool get enterAmountIsMoreThanMaxAmount => _enterAmountIsMoreThanMaxAmount;

  // Reset all variables
  void resetVariables() {
    // Error message
    _apiMessage = nullString;

    // Currency related
    selectedSourceCurrency.value = null;
    selectedDestinationCurrency.value = null;
    _swapData.value = null;
    selectedSourceWallet.value = null;
    _sourceCurrencies.clear();
    _destinationCurrencies.clear();
    _targetCalculationAmount = null;
    _isSourceToDest = null;

    // Timer related
    _resetCounter();

    // Text Editing related
    _sourceAmountController.clear();
    _destinationAmountController.clear();

    // Loading related
    _isSwapLoading.value = false;

    _isReversingCurrencies.value = false;
    _enterAmountIsLessThanMinAmount.value = false;
    _enterAmountIsMoreThanMaxAmount.value = false;
  }

  void _resetCounter() {
    _counter.value = defaultTimerInSeconds;
  }

  // Set selected source
  void handleSelectedSourceCurrency(String symbol) {
    selectedSourceCurrency.value = _sourceCurrencies.firstWhereOrNull(
      (item) => item.token == symbol,
    );

    // Change source wallet
    findSelectedSourceWallet(symbol);
  }

  // Set selected destination
  void handleSelectedDestinationCurrency(String symbol) {
    selectedDestinationCurrency.value = _destinationCurrencies.firstWhereOrNull(
      (item) => item.token == symbol,
    );
  }

  // Find wallet detail base on selected source currency
  void findSelectedSourceWallet(String symbol) {
    if (selectedSourceCurrency.value == null) return;

    selectedSourceWallet.value = walletController.walletDetails
        .firstWhereOrNull((wallet) => wallet.symbol == symbol);
  }

  // Change text to valid string for show
  String changeAmountValue(num value) {
    return TextsController().convertDigitsByLocale(
      TextsController().removeTrailingZeros(
        value.toStringAsFixed(SwapController.maxDigitsAfterDot).seRagham(),
      ),
    );
  }

  // Polls api every [defaultTimerInSeconds] to update transfer rate button
  void startTimer() {
    _timer?.cancel();
    _counter.value = defaultTimerInSeconds;

    const oneSec = Duration(seconds: 1);

    _timer = Timer.periodic(oneSec, (Timer timer) {
      if (_counter.value > 0) {
        // reduce counter by one
        _counter.value--;
      } else {
        // when times up, re calculate the price
        if (_targetCalculationAmount != null && _isSourceToDest != null) {
          timer.cancel();
          _isButtonUpdating.value = true;

          calculateSwapRate(
            amount: _targetCalculationAmount!,
            isSourceToDest: _isSourceToDest!,
          ).then((_) {
            // reset the timer
            _resetCounter();
            _isButtonUpdating.value = false;
            // start timer again
            startTimer();
          });
        }
      }
    });
  }

  // Set text for source controller and call swap api
  void setSourceControllerText(String value) {
    // calculate min and max amount and set error message if entered amount is less than min amount or more than max amount
    getSourceMinMaxAmount();
    validateEnteredAmount();

    if (value.isEmpty) {
      destinationAmountController.text = '';
      return;
    }
    if (_isSwapLoading.value) return;

    final parsedValue = value.toNumValue();

    _targetCalculationAmount = parsedValue;

    if (parsedValue == 0) {
      _destinationAmountController.text = '';
      return;
    }

    // do not send api request if entered amount is less than min amount or more than max amount
    if (enterAmountIsLessThanMinAmount.value ||
        enterAmountIsMoreThanMaxAmount.value) {
      destinationAmountController.text = '';
      return;
    }

    EasyDebounce.debounce(
      'source_to_dest',
      const Duration(milliseconds: 500),
      () async {
        bool success = await calculateSwapRate(amount: parsedValue);

        if (!success) {
          showSnackBar(
            title: 'error'.tr,
            message: apiMessage,
            type: SnackBarType.fail,
          );
        }
      },
    );
  }

  // Set text for destination controller and call swap api
  void setDestinationControllerText(String value) {
    // calculate min and max amount and set error message if entered amount is less than min amount or more than max amount
    getSourceMinMaxAmount();
    validateEnteredAmount();

    if (value.isEmpty) {
      sourceAmountController.text = '';
      return;
    }
    if (_isSwapLoading.value) return;

    final parsedValue = value.toNumValue();

    _targetCalculationAmount = parsedValue;

    if (parsedValue == 0) {
      _sourceAmountController.text = '';
      return;
    }

    EasyDebounce.debounce(
      'dest_to_source',
      const Duration(milliseconds: 500),
      () async {
        bool success = await calculateSwapRate(
          amount: parsedValue,
          isSourceToDest: false,
        );

        if (!success) {
          showSnackBar(
            title: 'error'.tr,
            message: apiMessage,
            type: SnackBarType.fail,
          );
        }
      },
    );
  }

  Future<void> reverseCurrencies() async {
    if (_isReversingCurrencies.value) return;

    _isReversingCurrencies.value = true;

    // swap source and destination currency and clear text fields
    SwapCurrency? temp = selectedSourceCurrency.value;
    selectedSourceCurrency.value = selectedDestinationCurrency.value;

    // Find source wallet
    findSelectedSourceWallet(selectedSourceCurrency.value?.token ?? '');

    // reset source and destination amount text fields
    _sourceAmountController.text = '';
    _destinationAmountController.text = '';

    //refetch destination currencies based on new source currency
    await getSwapDestinationCurrency();

    // find the [temp] currency in new destination currency list and set it as selected destination currency
    if (temp != null) {
      selectedDestinationCurrency.value = _destinationCurrencies
          .firstWhereOrNull((currency) => currency.id == temp.id);
    } else {
      selectedDestinationCurrency.value = null;
    }

    _isReversingCurrencies.value = false;
  }

  /// -------------------------------------------------------------
  /// Swap source min and max amount
  /// -------------------------------------------------------------
  (num, num) getSourceMinMaxAmount() {
    num minAmount = selectedDestinationCurrency.value?.minAmount ?? 0;
    num maxAmount = selectedDestinationCurrency.value?.maxAmount ?? 0;

    // cut min amount and max amount to 5 digits after decimal point
    // round up min amount with the last decimal point with one digit
    minAmount = normalizeMinAmount(minAmount) ?? 0;

    return (minAmount, maxAmount);
  }

  void validateEnteredAmount() {
    (num, num) result = getSourceMinMaxAmount();

    num minAmount = result.$1;
    num maxAmount = result.$2;

    num enteredAmount = DynamicConverter.toNumValue(
      sourceAmountController.value.text.removeSeRagham().toEnglishDigit(),
    );

    enterAmountIsLessThanMinAmount.value =
        sourceAmountController.value.text.isNotEmpty &&
        enteredAmount < minAmount;

    enterAmountIsMoreThanMaxAmount.value =
        sourceAmountController.value.text.isNotEmpty &&
        enteredAmount > maxAmount;
  }

  num? normalizeMinAmount(num? value) {
    if (value == null) return null;

    String str = value.toString();

    // no decimal part
    if (!str.contains('.')) return value;

    List<String> parts = str.split('.');
    String integerPart = parts[0];
    String decimalPart = parts[1];

    // integer like 13.0
    if (DynamicConverter.toNumValue(decimalPart) == 0) {
      return DynamicConverter.toNumValue(integerPart);
    }

    double increment = 1 / BigInt.from(10).pow(decimalPart.length).toDouble();

    return value + increment;
  }

  /// -------------------------------------------------------------
  /// Swap Info
  /// -------------------------------------------------------------

  // Get swap info
  Future<bool> getSwapInfo() async {
    bool isSuccess = false;
    String url = '${serverController.server.swapServerAddress}info';

    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        isSuccess = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        isSuccess = false;
      },
      onSuccess: (response) {
        _apiMessage = nullString;
        _swapInfo = SwapInfo.fromJson(response.data['data']);
        isSuccess = true;
      },
    );

    return isSuccess;
  }

  @override
  void onClose() {
    _timer?.cancel();

    sourceAmountController.dispose();
    destinationAmountController.dispose();

    super.onClose();
  }

  /// -------------------------------------------------------------
  /// Swap currencies (source and destination)
  /// -------------------------------------------------------------

  // Fetch source currency from api
  Future<List<SwapCurrency>> getSwapSourceCurrencies() async {
    String url = '${serverController.server.swapServerAddress}currency/source';
    // get swap currencies from api
    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _sourceCurrencies = [];
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _sourceCurrencies = [];
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) {
        _apiMessage = nullString;
        _sourceCurrencies = List<SwapCurrency>.from(
          response.data['data'].map(
            (currency) => SwapCurrency.fromJson(currency),
          ),
        );
      },
    );

    return _sourceCurrencies;
  }

  Future<List<SwapCurrency>> getSwapDestinationCurrency() async {
    String url =
        '${serverController.server.swapServerAddress}currency/destination/100';

    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _destinationCurrencies = [];
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _destinationCurrencies = [];
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) {
        _apiMessage = nullString;
        _destinationCurrencies = List<SwapCurrency>.from(
          response.data['data'].map(
            (currency) => SwapCurrency.fromJson(currency),
          ),
        );
      },
    );

    return _destinationCurrencies;
  }

  /// -------------------------------------------------------------
  /// Swap rate
  /// -------------------------------------------------------------

  // Api call for swap
  Future<bool> calculateSwapRate({
    required num amount,
    bool isSourceToDest = true,
  }) async {
    bool isSuccess = false;

    int sourceAmount = 0;
    int destAmount = 0;

    _isSourceToDest = isSourceToDest;

    sourceAmount = DynamicConverter.toNumValue(
      selectedSourceCurrency.value?.id,
    ).toInt();
    destAmount = DynamicConverter.toNumValue(
      selectedDestinationCurrency.value?.id,
    ).toInt();

    if (isSourceToDest) {
      destinationAmountController.text = '';
    } else {
      sourceAmountController.text = '';
    }

    _isSwapLoading.value = true;

    Map<String, dynamic> body = {
      'amount': DynamicConverter.toNumValue(
        amount.toString().removeSeRagham().toEnglishDigit(),
      ),
      'destination_token_id': destAmount,
      'source_token_id': sourceAmount,
      'is_source_amount': isSourceToDest,
    };

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: '${serverController.server.swapServerAddress}transfer/rate',
      data: body,
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        _swapData.value = SwapData.fromJson(response.data['data']);

        if (_swapData.value!.destinationAmount < 0) {
          showSnackBar(
            title: 'error'.tr,
            message: 'entered_amount_less_than_allowed'.tr,
            type: SnackBarType.fail,
          );
        } else {
          //fill source to destination amount
          if (isSourceToDest) {
            _destinationAmountController.text = TextsController()
                .convertDigitsByLocale(
                  TextsController().removeTrailingZeros(
                    _swapData.value!.destinationAmount.toStringAsFixed(
                      maxDigitsAfterDot,
                    ),
                  ),
                );
          } else {
            //fill destination to source amount
            _sourceAmountController.text = TextsController()
                .convertDigitsByLocale(
                  TextsController().removeTrailingZeros(
                    _swapData.value!.sourceAmount.toStringAsFixed(
                      maxDigitsAfterDot,
                    ),
                  ),
                );
          }
        }

        isSuccess = true;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        isSuccess = false;
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        isSuccess = false;
      },
    );

    _isSwapLoading.value = false;

    return isSuccess;
  }

  /// -------------------------------------------------------------
  /// Swap history
  /// -------------------------------------------------------------
  Future<List<SwapHistory>> _getSwapHistory(
    int pageKey, {
    int? pageLimit,
  }) async {
    final completer = Completer<List<SwapHistory>>();

    final url = Uri.parse(serverController.server.swapServerAddress)
        .resolve('history')
        .replace(
          queryParameters: {
            'page': pageKey.toString(),
            if (pageLimit != null) 'per_page': pageLimit.toString(),
          },
        );

    await ApiService.instance.request(
      url: url.toString(),
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onSuccess: (response) {
        _apiMessage = nullString;
        List<SwapHistory> historyList = List<SwapHistory>.from(
          (response.data['data'] as List? ?? []).map(
            (history) => SwapHistory.fromJson(history),
          ),
        );
        completer.complete(historyList);
      },
    );

    return completer.future;
  }

  /// -------------------------------------------------------------
  /// Swap history details
  /// -------------------------------------------------------------
  Future<SwapHistory?> getSwapHistoryDetail(String id) async {
    SwapHistory? swapHistoryDetail;

    String url = '${serverController.server.swapServerAddress}detail/$id';

    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) async {
        final item = response.data?['data'];
        if (item != null) {
          swapHistoryDetail = SwapHistory.fromJson(item);
        }
      },
    );

    return swapHistoryDetail;
  }

  /// -------------------------------------------------------------
  /// Swap transfer
  /// -------------------------------------------------------------
  Future<bool> swapTransfer({required num amount}) async {
    _isTransferring.value = true;
    bool isSuccess = false;

    num sourceAmount = DynamicConverter.toNumValue(
      selectedSourceCurrency.value?.id,
    ).toInt();

    num destAmount = DynamicConverter.toNumValue(
      selectedDestinationCurrency.value?.id,
    ).toInt();

    Map<String, dynamic> body = {
      'amount': DynamicConverter.toNumValue(
        amount.toString().removeSeRagham().toEnglishDigit(),
      ),
      'destination_token_id': destAmount,
      'source_token_id': sourceAmount,
    };

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: '${serverController.server.swapServerAddress}transfer',
      data: HttpController().setBody(body: body),
      headers: HttpController().getHeader(),
      onSuccess: (response) {
        _swapData.value = SwapData.fromJson(response.data['data']);

        isSuccess = true;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        isSuccess = false;
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        isSuccess = false;
      },
    );

    _isTransferring.value = false;

    return isSuccess;
  }
}
