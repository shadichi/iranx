// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../models/purchase/factor.dart';
import '../../res/common/universal_converter.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/snack_bars.dart';
import '../bank_controller.dart';
import '../crypto/crypto_calculator_controller.dart';
import '../gateway_controller.dart';
import '../http/http_controller.dart';
import '../profile/wallet/wallet_controller.dart';
import '../server_controller.dart';

class InvoicePurchaseController extends GetxController {
  //needed Controllers

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  BankController bankController = BankController();

  GatewayController gatewayController = GatewayController();

  // Timer related vars
  Timer? timer;
  RxInt counter = 30.obs;
  RxBool isOtpTimerFinished = false.obs;

  RxBool isRefetchingFactor = false.obs;

  String _apiMessage = '';

  Factor? factor;

  //fee for transaction
  RxNum blockchainTransactionFee = RxNum(0);

  //total balance of wallet
  num totalWalletBalance = 0;

  //wallet related controller
  RxBool useWalletBalance = false.obs;
  RxBool shouldUseWalletBalance = false.obs;

  // payable amount
  RxNum walletPayableAmount = RxNum(0);
  RxNum bankPayableAmount = RxNum(0);

  //discount related
  final RxNum _discountPrice = RxNum(0.0); // Initial value can be int or double
  final RxString _discountCode = nullString.obs;
  final RxBool _isDiscountLoading = false.obs;
  final RxBool _isDiscountCodeApplied = false.obs;
  final RxBool _isPaymentGraterThanWallet = false.obs;

  //request factor and tax related
  final RxBool _isFactorRequested = false.obs;
  final RxInt _vat = 0.obs;

  String get apiMessage => _apiMessage;

  Rx<num> get discountPrice => _discountPrice;

  RxString get discountCode => _discountCode;

  RxBool get isDiscountLoading => _isDiscountLoading;

  RxBool get isDiscountCodeApplied => _isDiscountCodeApplied;

  RxBool get isPaymentGraterThanWallet => _isPaymentGraterThanWallet;

  RxBool get isFactorRequested => _isFactorRequested;

  RxInt get vat => _vat;

  void toggleFactorRequested() =>
      _isFactorRequested.value = !_isFactorRequested.value;

  void resetTimer() {
    counter.value = 30;
    isOtpTimerFinished.value = false;

    timer?.cancel();
  }

  void resetInvoiceVariables() {
    //re-init controllers
    bankController = BankController();
    gatewayController = GatewayController();

    //remove discount
    _isDiscountCodeApplied.value = false;
    _discountPrice.value = 0;
    _discountCode.value = nullString;

    //remove request factor
    _isFactorRequested.value = false;

    //remove discount loading
    _isDiscountLoading.value = false;

    //remove use wallet balance
    useWalletBalance.value = false;

    _isPaymentGraterThanWallet.value = false;

    resetTimer();
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    timer = Timer.periodic(oneSec, (Timer timer) {
      if (counter.value == 0) {
        isOtpTimerFinished.value = true;
        timer.cancel();
      } else {
        counter.value--;
      }
    });
  }

  String getSelectedGatewaySlug() {
    if (useWalletBalance.value && !isPaymentGraterThanWallet.value) {
      return WalletController.walletSlug;
    } else {
      return gatewayController.getSelectedGateway?.slug ?? '';
    }
  }

  /// Calculates the final amounts to be paid from the user's wallet and via bank transfer.
  ///
  /// The calculation depends on the state of [useWalletBalance] and the available
  /// [totalWalletBalance] in relation to the [factor!.totalPrice].
  ///
  /// Business rules applied:
  /// - If [totalWalletBalance] is 0, the full amount is charged via bank.
  /// - If the total price (in Rial) exceeds [WalletController.maxChargeGateway],
  ///   the wallet is used first, and the remainder charged via bank.
  /// - If [useWalletBalance] is true and the wallet balance is sufficient, the full
  ///   amount is deducted from the wallet.
  /// - If [useWalletBalance] is true but the wallet balance is insufficient, the
  ///   wallet balance is fully used, and the remainder is charged via bank.
  /// - If [useWalletBalance] is false, the full amount is charged via bank.
  ///
  /// The results are stored in [walletPayableAmount] and [bankPayableAmount].
  /// UI updates are triggered by updating these reactive values.
  void calculateTotalPrice({
    bool discountApplied = false,
    bool discountRemoved = false,
    String? discountCode,
  }) async {
    if (factor == null) return;

    num totalPrice = factor!.totalPrice;
    var price = totalPrice;
    num walletBalance = DynamicConverter.toNumValue(
      cryptoCalculatorController.specificWalletBalance.value,
    );

    //apply discount logic
    if (discountApplied) {
      if (discountCode != null) {
        final bool applyDiscountResult;

        applyDiscountResult = await applyDiscount(factor!.id, discountCode);

        if (applyDiscountResult) {
          var discountValue = _discountPrice.value;
          //calculate total price
          price = totalPrice - discountValue;
        } else {
          //invalid discount when show some error
          showSnackBar(
            title: 'error'.tr,
            message: apiMessage,
            type: SnackBarType.fail,
          );
        }
      }
    }
    //in case of discount removed change discount related vars
    if (discountRemoved) {
      _isDiscountCodeApplied.value = false;
      _discountPrice.value = 0;

      update();
    }

    //in case of no changed happen for the discount at the moment but already applied before
    if (!discountRemoved && !discountApplied && _isDiscountCodeApplied.value) {
      price = totalPrice - _discountPrice.value;
    }

    _vat.value = ((price / 100) * factor!.wagePercentTax).round();

    //add tax only if formal factor is requested
    if (_isFactorRequested.value) {
      price = price + _vat.value;
    }

    if (useWalletBalance.value) {
      if (walletBalance >= price) {
        bankPayableAmount.value = 0;
        walletPayableAmount.value = price;
        _isPaymentGraterThanWallet.value = false;
      } else {
        bankPayableAmount.value = price - walletBalance;
        walletPayableAmount.value = walletBalance;
        _isPaymentGraterThanWallet.value = true;
      }
    } else {
      bankPayableAmount.value = price;
      walletPayableAmount.value = 0;
    }
  }

  Future<bool> applyDiscount(String factorId, String discountCode) async {
    final result = Completer<bool>();
    _isDiscountLoading.value = true;

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      data: HttpController().setBody(body: {'discount_code': discountCode}),
      url: '${serverController.server.serverAddress}factors/$factorId/discount',
      onSuccess: (response) {
        _isDiscountCodeApplied.value = true;
        _discountCode.value = discountCode;
        _discountPrice.value = DynamicConverter.toNumValue(
          response.data['data']['discount_value'],
        );
        result.complete(true);
      },
      onCatchDioException: (error) {
        _isDiscountCodeApplied.value = false;
        _discountCode.value = nullString;
        _discountPrice.value = 0;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _isDiscountCodeApplied.value = false;
        _discountCode.value = nullString;
        _discountPrice.value = 0;
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
    );

    _isDiscountLoading.value = false;

    return result.future;
  }

  /// Handles the user's interaction with the "Use Wallet Balance" switch.
  ///
  /// This function enforces business rules regarding wallet usage and updates the
  /// reactive state ([useWalletBalance] and [shouldUseWalletBalance]) accordingly
  /// *before* triggering a recalculation of the payable amounts.
  ///
  /// Business rules applied:
  /// - If [factor] is `null`, no action is taken.
  /// - If [totalWalletBalance] is `0`, the wallet cannot be used:
  ///   - [useWalletBalance] is set to `false`.
  ///   - [shouldUseWalletBalance] is set to `true` (switch is disabled).
  /// - If the order's total price (in Rial) exceeds [WalletController.maxChargeGateway]:
  ///   - [useWalletBalance] is forced to `true`.
  ///   - [shouldUseWalletBalance] is set to `true` (switch is locked ON).
  /// - Otherwise:
  ///   - [useWalletBalance] reflects the user's choice ([value]).
  ///   - [shouldUseWalletBalance] is set to `false` (switch is interactive).
  ///
  /// After applying the rules, [calculateTotalPrice] is called
  /// to update the payment breakdown based on the new state.
  /// UI updates are triggered by updating these reactive values.
  void switchWalletUsageActivation(bool value) {
    if (factor == null) return;

    if (totalWalletBalance == 0) {
      //if not having any balance, disable wallet usage
      useWalletBalance.value = false;
      shouldUseWalletBalance.value = true;
    } else if (factor!.totalPrice > walletController.maxPaymentByGateway) {
      //if total price in rial is more than walletController.maxChargeGateway => force use wallet
      useWalletBalance.value = true;
      shouldUseWalletBalance.value = true;
    } else {
      //otherwise change the balance based on user selection
      useWalletBalance.value = value;
      shouldUseWalletBalance.value = false;
    }

    // if user used the all stock button, true the use wallet balance at start
    if (cryptoCalculatorController.isAllStockButtonUsed) {
      useWalletBalance.value = true;
    }

    calculateTotalPrice();
  }

  /// Calculates the blockchain withdrawal fee based on the current [factor].
  ///
  /// - If [factor] is `null`, the method exits without making changes.
  /// - If [order.transaction_fee] is available, the fee is calculated as:
  ///   `withdrawFee * selectedCurrency.price`.
  /// - The result is stored in [blockchainTransactionFee] inside `setState()`
  ///   to ensure the UI is updated accordingly.
  void calculateBlockchainFee() {
    if (factor == null) return;

    if (factor!.withdrawFee != null) {
      blockchainTransactionFee.value =
          factor!.withdrawFee! * factor!.selectedCurrency.price;
    }
  }

  bool isPartialWalletPayment() =>
      useWalletBalance.value &&
      _isPaymentGraterThanWallet.value &&
      walletPayableAmount.value > 0 &&
      bankPayableAmount.value > 0;
}
