// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../../models/crypto/discount_coin/discount_coin.dart';
import '../../models/crypto/discount_coin/other_exchange_price.dart';
import '../../models/route/routes_name.dart';
import '../../res/common/universal_converter.dart';
import '../../res/enum/order_type.dart';
import '../authentication/auth_controller.dart';
import '../http/http_controller.dart';
import '../routes/app_navigator.dart';
import '../server_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/key/all_controllers_key.dart';
import 'crypto_calculator_controller.dart';
import 'trade_controller.dart';

class DiscountCryptoController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  // All variable
  static num defaultDiscountAmount = 10;
  static num defaultDiscountPercent = 10;
  static String defaultDiscountSlug = 'tether10';

  static int defaultRetryTimeMinutes = 30;

  String _apiMessage = nullString;
  final RxBool _isSaveOrderLoading = false.obs;
  Crypto? _crypto;
  DiscountCoin? _discountCoin;

  Timer? _timer;

  DateTime? tryAgainTime;

  final RxInt _ticker = 0.obs;

  Rx<DateTime?> _targetTomorrowTime = Rx<DateTime?>(null);

  // All getter
  Timer? get timer => _timer;

  RxInt get ticker => _ticker;

  Rx<DateTime?> get targetTomorrowTime => _targetTomorrowTime;

  String get apiMessage => _apiMessage;

  RxBool get saveOrderLoading => _isSaveOrderLoading;

  Crypto? get crypto => _crypto;

  DiscountCoin? get discountCoin => _discountCoin;

  num get currencyPrice =>
      (_crypto?.sellToCustomerCurrencyPrice ?? 0).toNumValue();

  num get discountAmount => _discountCoin?.amount ?? defaultDiscountAmount;

  num get discountPercent => _discountCoin?.percent ?? defaultDiscountPercent;

  num get priceBeforeDiscount =>
      currencyPrice / ((100 - discountPercent) / 100);

  String get discountSymbol => _discountCoin?.slug ?? defaultDiscountSlug;

  /// Returns the remaining duration between the current local time
  /// and the target tomorrow time.
  ///
  /// If `_targetTomorrowTime` is null or the difference is negative,
  /// it returns zero duration to indicate no remaining time.
  Duration get remainingTime {
    if (_targetTomorrowTime.value == null) return Duration.zero;
    Duration diff = _targetTomorrowTime.value!.difference(
      DateTime.now().toLocal(),
    );
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Starts a periodic timer that ticks every second.
  ///
  /// On each tick, increments the `_ticker` observable value,
  /// which triggers reactive updates in the UI or other listeners.
  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _ticker.value++);
  }

  /// Resets the timer and related state values.
  ///
  /// Cancels the running timer, resets `_ticker` to zero,
  /// clears `tryAgainTime`, and resets `_targetTomorrowTime`
  /// to a new observable with null value.
  void resetTimerValues() {
    _timer?.cancel();
    _ticker.value = 0;
    tryAgainTime = null;
    _targetTomorrowTime = Rx<DateTime?>(null);
  }

  Future<bool> getCryptoDetails({required String symbol}) async {
    bool result = false;

    String url =
        '${serverController.server.serverAddressWithoutV}public/modules/crypto/v1/client/getBySlug/$symbol';

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: url,
      headers: HttpController().getHeader(needAuth: false),
      onSuccess: (response) {
        _crypto = Crypto.fromJson(response.data['data']);
        result = true;
      },
      onCatchDioException: (error) {
        _crypto = null;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _crypto = null;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return result;
  }

  Future<bool> getDiscountCrypto({required StrapiRequestInput inputs}) async {
    bool result = false;
    String queryString = '';

    if (inputs.populate != null) {
      queryString += 'populate=${inputs.populate}';
    }

    String url =
        '${serverController.server.strapiServerAddress}discount-coin?$queryString';

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: url,
      headers: HttpController().getHeader(needAuth: false),
      onCatchDioException: (error) {
        _discountCoin = null;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _discountCoin = null;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) {
        _discountCoin = DiscountCoin.fromJson(response.data['data']);
        result = true;
      },
    );

    return result;
  }

  Future<List<OtherExchangePrice>?> getOtherExchangePrice() async {
    List<OtherExchangePrice>? otherPrice;

    String url =
        '${serverController.server.serverAddress}currencyLog/listTetherPrice';

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: url,
      headers: HttpController().getHeader(needAuth: false),
      onSuccess: (response) {
        final data = response.data['data'];

        otherPrice = data == null
            ? null
            : (data as List)
                  .map((e) => OtherExchangePrice.fromJson(e))
                  .toList();
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        otherPrice = null;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        otherPrice = null;
      },
    );

    return otherPrice;
  }

  Future<bool> fillValuesInCryptoCalculatorController() async {
    if (_crypto != null && authController.isAuth) {
      cryptoCalculatorController.setCryptoOrderType =
          OrderType.buyFromIranicard;

      cryptoCalculatorController.initialCryptoDetails(_crypto!);

      cryptoCalculatorController.resetCryptoRelatedValue();

      //set hasCustodial to true for tether_10
      cryptoCalculatorController.setHasCustodial(true);

      cryptoCalculatorController.setDefaultSelectedSellAndBuyType();

      await tradeController.getDefaultNetwork(_crypto!.symbol);
      if (tradeController.defaultNetwork != null) {
        cryptoCalculatorController.setQtyControllerText(
          discountAmount.toString(),
        );

        await cryptoCalculatorController.needToShowLackOfInventory(
          needRequestBalance: true,
        );

        return true;
      } else {
        return false;
      }
    }
    return true;
  }

  Future<void> navigateToInvoiceScreen() async {
    _isSaveOrderLoading.value = true;

    // Request for pre save order then if success navigate to invoice
    final bool result = await cryptoCalculatorController.requestForSaveOrder(
      calculateNetwork: false,
    );

    if (result) {
      final String symbol =
          cryptoCalculatorController.crypto?.symbol ??
          cryptoCalculatorController.tradeController.defaultCrypto;
      AppNavigator.go(
        route:
            '/${RoutesName.discountCryptoScreen}/$symbol/${RoutesName.invoiceScreen}/${cryptoCalculatorController.tradeController.saveOrderResponse?.factorId ?? ''}',
        extra: {
          'source': AppNavigator.getCurrentUrl(),
          //this is for tether_10
          'isDiscountCrypto': 'true',
        },
      );
    }

    _isSaveOrderLoading.value = false;
  }

  Future<DateTime?> getOrderTimeInLastDay() async {
    DateTime? dateTime;

    String url =
        '${serverController.server.serverAddressWithoutV}modules/crypto/v1/client/getTenTetherOrderInLastDay';

    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        dateTime = null;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        dateTime = null;
      },
      onSuccess: (response) {
        dateTime = DynamicConverter.toNullableDateTimeValue(
          response.data['data'],
        );
      },
    );

    return dateTime;
  }
}
