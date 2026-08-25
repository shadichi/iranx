// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:easy_debounce/easy_debounce.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../models/create_order/sell_crypto_operation.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/purchase_type.dart';
import '../../res/enum/selected_buy_type.dart';
import '../../res/enum/selected_sell_type.dart';
import '../../screens/crypto/reset_crypto_related_values_params.dart';
import '../../widgets/common/custom_modal_bottom_sheet.dart';
import '../../widgets/common/snack_bars.dart';
import '../../widgets/wallet/otp_modal.dart';
import '../authentication/auth_controller.dart';
import '../bank_controller.dart';
import '../profile/wallet/wallet_controller.dart';
import '../purchase/default_purchase_controller.dart';
import '../stock_controller.dart';
import '../utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/create_order/buy_crypto_operation.dart';
import '/../models/create_order/save_order.dart';
import '/../models/crypto/crypto.dart';
import '/../models/crypto/crypto_network.dart';
import '/../models/crypto/request_for_price.dart';
import '/../models/price/price_form/price_form.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import 'crypto_polling_service.dart';
import 'trade_controller.dart';

//*  //buy from customer = sell to iranicard
//*  //sell to customer = buy from iranicard

class CryptoCalculatorController extends GetxController {
  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  DefaultPurchaseController defaultPurchaseController = Get.find(
    tag: AllControllersKey.defaultPurchaseControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  BankController bankController = BankController();

  CryptoNetwork? _defaultCustodialWalletNetwork;

  final TextEditingController _rialController = TextEditingController();

  final TextEditingController _qtyController = TextEditingController();

  final TextEditingController _calculatorQtyController =
      TextEditingController();

  final TextEditingController _networkTextEditingController =
      TextEditingController();

  final TextEditingController _walletAddressTextEditingController =
      TextEditingController();

  final TextEditingController _transactionListTextEditingController =
      TextEditingController();

  bool _isWalletAddressValid = true;

  final TextEditingController _walletMemoTagTextEditingController =
      TextEditingController();

  bool _isWalletMemoTagValid = true;

  final RxString _cryptoFinalPrice = '0'.obs;

  final RxString _portfolioCryptoPrice = '0'.obs;

  Crypto? _portfolioCrypto;

  double _priceMakerWage = 0.0;

  final RxBool _isSaveOrderLoading = false.obs;

  final Rx<OrderType> _cryptoOrderType = OrderType.buyFromIranicard.obs;

  final Rx<OrderType> _calculatorOrderType = OrderType.buyFromIranicard.obs;

  final RxBool _depositSellToWallet = true.obs;

  SelectedBuyType _selectedBuyType = SelectedBuyType.none;

  final Rx<SelectedSellType> _selectedSellType = Rx<SelectedSellType>(
    SelectedSellType.none,
  );

  final RxBool _needMemoTagCheck = false.obs;

  Crypto? _crypto;

  Crypto? _calculatorCrypto;

  Crypto? _selectedCrypto;

  String _qtyValue = nullString;

  String _rialValue = nullString;

  double _minQty = 0.0;

  double _maxQty = 0.0;

  double _minAmount = 0.0;

  double _maxAmount = 0.0;

  bool _hasCustodial = false;

  final RxString _lackOfInventory = nullString.obs;

  bool _isSellToCustodialWalletActive = false;

  bool _isTransferToCustodialWalletActive = false;

  final RxBool _isPriceAmountLoading = false.obs;

  final RxBool _isQtyAmountLoading = false.obs;

  int _selectedNetworkIndex = -1;

  final Rxn<CryptoNetwork?> _selectedNetwork = Rxn<CryptoNetwork?>();

  int _numberOfAllowedDecimalDigits = 0;

  bool _needRequestForPrice = false;

  final RxBool _needToShowWalletBalance = false.obs;

  final RxString _specificWalletBalance = ''.obs;

  final RxString _walletBalanceCurrency = ''.obs;

  SaveOrder? _saveOrderParams;

  static String custodialSlug = 'custodial';

  bool _isSelectedTradeActive = true;

  //otherwise just set reissue factor logic
  bool isOtpModalOpened = false;

  // true if need to set initial network (critical for order books crypto when no network selected)
  bool needSetInitialNetwork = true;

  //Polling Service instance
  CryptoPollingService? cryptoPollingService;

  //all stock button used
  bool isAllStockButtonUsed = false;

  //all getter
  RxBool get needMemoTagCheck => _needMemoTagCheck;

  RxBool get depositSellToWallet => _depositSellToWallet;

  SelectedBuyType get selectedBuyType => _selectedBuyType;

  SelectedSellType get selectedSellType => _selectedSellType.value;

  bool get productHasStock =>
      _crypto != null &&
      _crypto!.stockStatus != null &&
      _crypto!.stockStatus != StockController.inStock;

  TextEditingController get qtyController => _qtyController;

  TextEditingController get calculatorQtyController => _calculatorQtyController;

  TextEditingController get rialController => _rialController;

  TextEditingController get networkTextEditingController =>
      _networkTextEditingController;

  TextEditingController get walletAddressTextEditingController =>
      _walletAddressTextEditingController;

  TextEditingController get transactionListTextEditingController =>
      _transactionListTextEditingController;

  bool get isWalletAddressValid =>
      _isWalletAddressValid &&
      _walletAddressTextEditingController.text.trim().isNotEmpty;

  TextEditingController get walletMemoTagTextEditingController =>
      _walletMemoTagTextEditingController;

  bool get isWalletMemoTagValid =>
      _isWalletMemoTagValid &&
      !(!_needMemoTagCheck.value &&
          _crypto
                  ?.buyFromIraniCardNetworks[_selectedNetworkIndex]
                  .sameAddress ==
              true &&
          _walletMemoTagTextEditingController.text.trim().isEmpty);

  double get priceMakerWage => _priceMakerWage;

  RxString get cryptoFinalPrice => _cryptoFinalPrice;

  RxString get portfolioCryptoPrice => _portfolioCryptoPrice;

  Crypto? get portfolioCrypto => _portfolioCrypto;

  Rx<OrderType> get cryptoOrderType => _cryptoOrderType;

  Rx<OrderType> get calculatorOrderType => _calculatorOrderType;

  int get selectedNetworkIndex => _selectedNetworkIndex;

  RxBool get isSaveOrderLoading => _isSaveOrderLoading;

  RxString get lackOfInventory => _lackOfInventory;

  double get minQty => _minQty;

  double get maxQty => _maxQty;

  double get minAmount => _minAmount;

  double get maxAmount => _maxAmount;

  bool get hasCustodial => _hasCustodial;

  bool get isSellToCustodialWalletActive => _isSellToCustodialWalletActive;

  String get qtyValue => _qtyValue;

  int get numberOfAllowedDecimalDigits => _numberOfAllowedDecimalDigits;

  String get rialValue => _rialValue;

  Crypto? get crypto => _crypto;

  Crypto? get calculatorCrypto => _calculatorCrypto;

  bool get needRequestForPrice => _needRequestForPrice;

  RxBool get isPriceAmountLoading => _isPriceAmountLoading;

  RxBool get isQtyAmountLoading => _isQtyAmountLoading;

  Rxn<CryptoNetwork?> get selectedNetwork => _selectedNetwork;

  RxBool get needToShowWalletBalance => _needToShowWalletBalance;

  RxString get specificWalletBalance => _specificWalletBalance;

  RxString get walletBalanceCurrency => _walletBalanceCurrency;

  bool get isSelectedTradeActive => _isSelectedTradeActive;

  //all setter

  set setSelectedBuyType(SelectedBuyType type) => _selectedBuyType = type;

  set setSelectedSellType(SelectedSellType type) =>
      _selectedSellType.value = type;

  set setCryptoCalculator(Crypto value) {
    _calculatorCrypto = value;
    _needRequestForPrice = value.orderBook;
    update();
  }

  set saveOrderParams(SaveOrder? value) => _saveOrderParams = value;

  set setCryptoOrderType(OrderType value) => _cryptoOrderType.value = value;

  set setCalculatorOrderType(OrderType value) =>
      _calculatorOrderType.value = value;

  set setRialValue(String value) => _rialValue = value;

  set setQtyValue(String value) => _qtyValue = value;

  set setSelectedNetworkIndex(int value) => _selectedNetworkIndex = value;

  set isWalletAddressValid(bool value) => _isWalletAddressValid = value;

  set isWalletMemoTagValid(bool value) => _isWalletMemoTagValid = value;

  //dashboard calculator related vars
  TabController? _calculatorTabController;

  set setCalculatorTabController(TabController value) =>
      _calculatorTabController = value;

  TabController? get calculatorTabController => _calculatorTabController;

  //trade body tab controller
  TabController? _tabController;

  TabController? get tabController => _tabController;

  set setTabController(TabController value) => _tabController = value;

  /// Checks if the selected trade is active or not.
  ///
  /// This method checks the [_cryptoOrderType] value and based on that,
  /// it checks the corresponding active property of the [_crypto] object.
  ///
  /// If the [_crypto] object is null, it returns false.
  ///
  /// Note that this method is used to determine if the selected trade is active
  /// or not, and it's used in the UI to show or hide the trade section.
  void getIsSelectedTradeActive() {
    bool result = false;

    switch (_cryptoOrderType.value) {
      case OrderType.buyFromIranicard:
        result = _crypto?.isSellToCustomerActive ?? false;
      case OrderType.sellToIranicard:
        result = _crypto?.isBuyFromCustomerActive ?? false;
    }

    _isSelectedTradeActive = result;
  }

  void setDefaultSelectedSellAndBuyType() {
    if (_cryptoOrderType.value == OrderType.buyFromIranicard) {
      /// Buy
      //2. if isCustodial and user has wallet balance, set it as default
      //3. otherwise directBuy will be selected as default
      if (_hasCustodial) {
        setSelectedBuyType = SelectedBuyType.custodialBuy;
      } else if (_crypto?.isBuyFromCustomerActive ?? false) {
        setSelectedBuyType = SelectedBuyType.directBuy;
      } else {
        setSelectedBuyType = SelectedBuyType.none;
      }
    } else if (_cryptoOrderType.value == OrderType.sellToIranicard) {
      /// Sell

      //1. if crypto man activated set it as default
      //2. if isCustodial and user has custodial wallet balance, set it as default
      //3. otherwise directSell will be selected as default

      if (_crypto?.isCryptoManActive ?? false) {
        setSelectedSellType = SelectedSellType.cryptoMan;
      } else if (_hasCustodial) {
        setSelectedSellType = SelectedSellType.custodialSell;
      } else if (_crypto?.isBuyFromCustomerActive ?? false) {
        setSelectedSellType = SelectedSellType.directSell;
      } else {
        setSelectedSellType = SelectedSellType.none;
      }
    }
  }

  num calculateOneUnitCurrencyPrice({Crypto? crypto, OrderType? orderType}) {
    if (crypto == null) return 0;

    num price = 0;
    switch (orderType) {
      case OrderType.buyFromIranicard:
        price = crypto.sellToCustomerCurrencyPrice;
      case OrderType.sellToIranicard:
        price = crypto.buyFromCustomerCurrencyPrice;
      default:
        {}
    }

    return price * crypto.dollarPrice;
  }

  void resetCrypto() {
    //! use with caution - only for [invoice] app link
    _crypto = null;
  }

  bool isCryptoManSellTypeSelected() =>
      _selectedSellType.value == SelectedSellType.cryptoMan;

  //Set index tabbar if come from calculator
  void setSelectedTab({required int index}) {
    //set tabbar index
    _tabController?.animateTo(
      index,
      duration: const Duration(milliseconds: 500),
    );
  }

  Future<void> fillValueFromCalculator() async {
    //Set selected tab based on the type
    setSelectedTab(
      index: _cryptoOrderType.value == OrderType.buyFromIranicard ? 0 : 1,
    );

    //Set cryptoCalculator to normal crypto for usage in trade screen
    initialCryptoDetails(_calculatorCrypto!);

    //Set Qty value
    setQtyControllerText(_calculatorQtyController.text, isFromCalculator: true);

    //Calculate lake of inventory
    await needToShowLackOfInventory(needRequestBalance: true);

    update();
  }

  //Clear text controller value if network change
  void clearCalculatorFormData() {
    // Clear calculator qty controller
    _calculatorQtyController.clear();

    setQtyControllerText('', isFromCalculator: true);
    setRialControllerText('', isFromCalculator: true);
  }

  void setSelectedNetwork(CryptoNetwork? value) =>
      _selectedNetwork.value = value;

  void setHasCustodial(bool value) => _hasCustodial = value;

  //initial value e.x: networks, min crypto price, max crypto price
  void initialCryptoDetails(Crypto crypto) {
    _crypto = crypto;
    _needRequestForPrice = crypto.orderBook;
  }

  //reset all crypto detail screen data if needed
  void resetCryptoRelatedValue({ResetCryptoRelatedValuesParams? params}) {
    params ??= ResetCryptoRelatedValuesParams().defaultValues;

    if (params.networkReset) {
      //reset both index and text of the network
      _selectedNetworkIndex = -1;
      _networkTextEditingController.text = '';
      _selectedNetwork.value = null;
    }
    //if change the crypto then reset the order type as well
    if (params.orderTypeReset) {
      _cryptoOrderType.value = OrderType.buyFromIranicard;
    }
    if (params.resetEnteredValues) {
      _calculatorQtyController.text = '';
      _qtyController.text = '';
      _rialController.text = '';
      _rialValue = nullString;
      _qtyValue = nullString;
    }

    if (params.needResetBuyType) {
      _selectedBuyType = SelectedBuyType.none;
    }

    if (params.needResetSellType) {
      _selectedSellType.value = SelectedSellType.none;
    }

    if (params.needResetInitialNetwork) {
      needSetInitialNetwork = true;
    }

    _needMemoTagCheck.value = false;
    _isSaveOrderLoading.value = false;
    _walletAddressTextEditingController.text = '';
    _transactionListTextEditingController.text = '';
    _walletMemoTagTextEditingController.text = '';
    _isQtyAmountLoading.value = false;
    if (params.needPriceReset) {
      _cryptoFinalPrice.value = '0';
      _lackOfInventory.value = nullString;
    }
    needToShowWalletBalanceSection();
    // getIsSelectedTradeActive();
    calculateFinalPrice();
    update();
  }

  //check custodial status
  Future<void> isUserHaveCustodial({required String symbol}) async {
    bool userHasActiveCustodialWallet = false;

    //check for user wallet enable as well as having the target custodial crypto wallet if Auth
    if (authController.isAuth) {
      await walletController.isWalletEnable();
      bool result = await walletController.getWalletDetails();

      if (result) {
        bool cryptoEnabled =
            walletController.walletDetails.firstWhereOrNull(
              (element) => element.symbol == symbol,
            ) !=
            null;

        userHasActiveCustodialWallet =
            walletController.hasCryptoWallet && cryptoEnabled;
      }
    } //check for crypto custodial status after user
    bool cryptoHasCustodial = checkForActivationOfCustodialForCrypto();

    //if both user has active custodial wallet & crypto has custodial => has custodial set to true
    _hasCustodial = userHasActiveCustodialWallet && cryptoHasCustodial;

    //check flags
    custodialChecker();
  }

  bool checkForActivationOfCustodialForCrypto() {
    var transferToCustodialActiveForTargetCrypto =
        _crypto!.isTransferToCustodialWalletActive &&
        _crypto!.custodialWallet.withdrawal.networks.isNotEmpty &&
        _cryptoOrderType.value == OrderType.buyFromIranicard;

    var sellToCustodialActiveForTargetCrypto =
        _crypto!.isSellToCustodialWalletActive &&
        _crypto!.custodialWallet.deposit.networks.isNotEmpty &&
        _cryptoOrderType.value == OrderType.sellToIranicard;

    //otherwise, set using crypto
    //'isTransferToCustodialWalletActive' - 'isSellToCustodialWalletActive'
    //and crypto 'custodialWallet' network
    //as well as active order type
    return transferToCustodialActiveForTargetCrypto ||
        sellToCustodialActiveForTargetCrypto;
  }

  //check custodial status
  void custodialChecker() {
    if (_crypto == null) return;

    //set network for custodial
    _hasCustodial ? _selectedNetworkIndex = 0 : -1;

    //check custodial in sell to iranicard is active and has network
    _isSellToCustodialWalletActive =
        _hasCustodial &&
        _crypto!.isSellToCustodialWalletActive &&
        _crypto!.custodialWallet.deposit.networks.isNotEmpty &&
        _cryptoOrderType.value == OrderType.sellToIranicard;

    //if network not empty and isSellToCustodialWalletActive return true
    //check isSellToCustodialWalletActive with depositEnable
    _isSellToCustodialWalletActive
        ? _isSellToCustodialWalletActive =
              _defaultCustodialWalletNetwork != null
              ? _defaultCustodialWalletNetwork!.depositEnable
              : _crypto!.custodialWallet.deposit.networks.first.depositEnable
        : false;

    //check custodial in buy from iranicard is active and has network
    _isTransferToCustodialWalletActive =
        _hasCustodial &&
        _crypto!.isTransferToCustodialWalletActive &&
        _crypto!.custodialWallet.withdrawal.networks.isNotEmpty &&
        _cryptoOrderType.value == OrderType.buyFromIranicard;

    //if network not empty and isTransferToCustodialWalletActive return true
    //check isTransferToCustodialWalletActive with withdrawEnable
    _isTransferToCustodialWalletActive
        ? _isTransferToCustodialWalletActive =
              _defaultCustodialWalletNetwork != null
              ? _defaultCustodialWalletNetwork!.withdrawEnable
              : _crypto!
                    .custodialWallet
                    .withdrawal
                    .networks
                    .first
                    .withdrawEnable
        : false;

    minMaxCalculator();
  }

  //calculate minimum and maximum of price and qty for crypto
  void needToShowWalletBalanceSection() {
    _needToShowWalletBalance.value = false;
    switch (_cryptoOrderType.value) {
      //if OrderType is buyFromIranicard, show wallet balance
      case OrderType.buyFromIranicard:
        {
          _needToShowWalletBalance.value = true;
        }

      //if OrderType is sellToIranicard, show wallet balance
      //if only custodial sell is active and user has the crypto specified wallet
      case OrderType.sellToIranicard:
        {
          if (_hasCustodial &&
              _isSellToCustodialWalletActive &&
              _selectedSellType.value == SelectedSellType.custodialSell) {
            _needToShowWalletBalance.value = true;
          }
        }
    }

    //fill specific balance with rial balance when OrderType is buyFromIranicard or purchase type is receivedFactor
    if (_cryptoOrderType.value == OrderType.buyFromIranicard ||
        defaultPurchaseController.purchaseType == PurchaseType.receivedFactor) {
      _specificWalletBalance.value =
          (walletController.walletDetails
                      .firstWhereOrNull(
                        (item) => item.symbol == WalletController.rialSymbol,
                      )
                      ?.price ??
                  0)
              .toString();

      _walletBalanceCurrency.value = 'toman'.tr;
      return;
    }

    final cryptoWallet = walletController.walletDetails.firstWhereOrNull(
      (element) => element.symbol == _crypto?.symbol,
    );

    if (cryptoWallet != null) {
      //fill specific balance with crypto wallet balance
      _specificWalletBalance.value = cryptoWallet.qty.toString();
      _walletBalanceCurrency.value = cryptoWallet.symbol;
    } else {
      //fill specific balance with total balance
      _specificWalletBalance.value = walletController.walletTotalBalance.value;
      _walletBalanceCurrency.value = 'toman'.tr;
    }
  }

  //calculate minimum and maximum of price and qty for crypto
  void minMaxCalculator() {
    _minQty = minQtyCalculator();
    _minAmount = minAmountCalculator(_minQty);
    _maxQty = maxQtyCalculator();
    _maxAmount = maxAmountCalculator(_maxQty);

    _numberOfAllowedDecimalDigits =
        TextsController().decimalCount(_minQty) ?? 0;
    update();
  }

  num getCurrentCurrencyPrice({required bool isFromCalculator}) {
    //fetch selected crypto from calculator or trade
    _setSelectedCrypto(isFromCalculator);
    if (_selectedCrypto == null) null;

    //if cryptoMan is the selected sell type, return cryptoManCurrencyPrice
    if (isCryptoManSellTypeSelected()) {
      return _selectedCrypto!.cryptoManCurrencyPrice;
    }

    // Calculate base on currency price
    if (isFromCalculator) {
      return switch (_calculatorOrderType.value) {
        OrderType.sellToIranicard =>
          _selectedCrypto!.buyFromCustomerCurrencyPrice,
        OrderType.buyFromIranicard =>
          _selectedCrypto!.sellToCustomerCurrencyPrice,
      };
    } else {
      return switch (_cryptoOrderType.value) {
        OrderType.sellToIranicard =>
          _selectedCrypto!.buyFromCustomerCurrencyPrice,
        OrderType.buyFromIranicard =>
          _selectedCrypto!.sellToCustomerCurrencyPrice,
      };
    }
  }

  /*
    min _crypto calculator
      1- calculate min based on the OrderType, divide desired value by dollar price
      2- cutDigitsAfterDot and user + 0.5 for avoiding mistake in removing digits
      3- compare the value if network selected with the selected withdrawMin and return the max
      Info: withdrawMin is just for buy from iranicard when not having custodial wallet

    when Having custodial wallet:
      Api provide custodialWallet which has its own deposit/withdrawal withdraw min
      We should find the min between network min and custodial wallet min
  */

  double minQtyCalculator() {
    if (_crypto == null) return 0.0;

    // // Determine network minimum based on the wallet action
    // num? networkMin =
    //     _isSellToCustodialWalletActive &&
    //         _selectedSellType.value == SelectedSellType.custodialSell
    //     ? _defaultCustodialWalletNetwork != null
    //           ? _defaultCustodialWalletNetwork!.withdrawMin
    //           : _crypto!.custodialWallet.deposit.networks.first.withdrawMin
    //     : _isTransferToCustodialWalletActive &&
    //           _selectedBuyType == SelectedBuyType.custodialBuy
    //     ? _defaultCustodialWalletNetwork != null
    //           ? _defaultCustodialWalletNetwork!.withdrawMin
    //           : _crypto!.custodialWallet.withdrawal.networks.first.withdrawMin
    //     : null;

    // //crypto man does not have custodial wallet
    // networkMin =
    //     (isCryptoManSellTypeSelected() && (_crypto?.isCryptoManActive ?? false))
    //     ? null
    //     : networkMin;

    // Calculate the minimum based on the order type
    double baseMin = _calculateBaseMin();

    // Adjust base minimum value
    double adjustedMin = TextsController()
        .cutDigitsAfterDot(baseMin >= 10 ? baseMin + 0.5 : baseMin)
        .clamp(0.0, double.infinity); // Ensure non-negative values

    // Get minimum for the selected network if applicable
    // num selectedNetworkMin = _getSelectedNetworkMin();

    // Final minimum quantity considering all conditions
    // double finalMin = max(selectedNetworkMin.toDouble(), adjustedMin);
    // return networkMin != null ? min(finalMin, networkMin.toDouble()) : finalMin;
    return adjustedMin;
  }

  // Helper function to calculate base minimum based on order type
  double _calculateBaseMin() {
    //if cryptoMan is the selected sell type, using minCryptoMan
    if (isCryptoManSellTypeSelected()) {
      return _crypto!.minCryptoMan / _crypto!.dollarPrice;
    }

    switch (_cryptoOrderType.value) {
      case OrderType.sellToIranicard:
        return _crypto!.minBuyFromCustomer / _crypto!.dollarPrice;
      case OrderType.buyFromIranicard:
        return _crypto!.minSellToCustomer / _crypto!.dollarPrice;
    }
  }

  // // Helper function to get the minimum for the selected network
  // num _getSelectedNetworkMin() {
  //   if (!_isTransferToCustodialWalletActive &&
  //       _selectedNetworkIndex != -1 &&
  //       _cryptoOrderType.value == OrderType.buyFromIranicard) {
  //     return _crypto!
  //             .buyFromIraniCardNetworks[_selectedNetworkIndex]
  //             .withdrawMin ??
  //         0.0;
  //   }
  //   return 0.0;
  // }

  // calculate min amount by using the minCrypto * desired currency * dollar price
  double minAmountCalculator(double minCrypto) {
    if (_crypto == null) return 0.0;

    double min = 0.0;

    //if cryptoMan is the selected sell type, use cryptoManCurrencyPrice
    if (isCryptoManSellTypeSelected()) {
      min = minCrypto * _crypto!.cryptoManCurrencyPrice * _crypto!.dollarPrice;
    } else {
      min = switch (_cryptoOrderType.value) {
        OrderType.sellToIranicard =>
          minCrypto *
              _crypto!.buyFromCustomerCurrencyPrice *
              _crypto!.dollarPrice,
        OrderType.buyFromIranicard =>
          minCrypto *
              _crypto!.sellToCustomerCurrencyPrice *
              _crypto!.dollarPrice,
      };
    }

    return min;
  }

  /*
    max _crypto! calculator
      1- calculate max based on the OrderType, divide desired value by dollar price
      2- cutDigitsAfterDot and user - 0.5 for avoiding mistake in removing digits
      3- no need to change in network selected situation

    when Having custodial wallet:
      Api provide custodialWallet which has its own deposit/withdrawal withdraw max
      We should find the min between network max and custodial wallet max
  */
  double maxQtyCalculator() {
    if (_crypto == null) return 0.0;

    // Determine network maximum based on the wallet action
    // num? networkMax = _getNetworkMax();

    // Calculate the base maximum based on the order type
    double baseMax = _calculateBaseMax();

    // Adjust the base maximum value
    double adjustedMax = _adjustMaxValue(baseMax);

    // Return the final maximum quantity considering all conditions
    // return networkMax != null
    //     ? min(adjustedMax, networkMax.toDouble())
    //     : adjustedMax;
    return adjustedMax;
  }

  // // Helper function to determine network maximum
  // num? _getNetworkMax() {
  //   //crypto man does not have custodial wallet
  //   if (isCryptoManSellTypeSelected()) return null;

  //   if (_isSellToCustodialWalletActive &&
  //       _selectedSellType.value == SelectedSellType.custodialSell) {
  //     return _defaultCustodialWalletNetwork != null
  //         ? _defaultCustodialWalletNetwork!.withdrawMax
  //         : _crypto!.custodialWallet.deposit.networks.first.withdrawMax;
  //   } else if (_isTransferToCustodialWalletActive &&
  //       _selectedBuyType == SelectedBuyType.custodialBuy) {
  //     return _defaultCustodialWalletNetwork != null
  //         ? _defaultCustodialWalletNetwork!.withdrawMax
  //         : _crypto!.custodialWallet.withdrawal.networks.first.withdrawMax;
  //   }
  //   return null;
  // }

  // Helper function to calculate the base maximum based on the order type
  double _calculateBaseMax() {
    //if cryptoMan is the selected sell type, using maxCryptoMan
    if (isCryptoManSellTypeSelected()) {
      return _crypto!.maxCryptoMan / _crypto!.dollarPrice;
    }

    switch (_cryptoOrderType.value) {
      case OrderType.sellToIranicard:
        return _crypto!.maxBuyFromCustomer / _crypto!.dollarPrice;
      case OrderType.buyFromIranicard:
        return _crypto!.maxSellToCustomer / _crypto!.dollarPrice;
    }
  }

  // Helper function to adjust the base maximum value
  double _adjustMaxValue(double baseMax) {
    double roundedMax = TextsController().cutDigitsAfterDot(baseMax);
    if (roundedMax <= 0.000001) return 0.000001;

    return roundedMax;
  }

  // calculate max amount by using the maxCrypto * desired currency * dollar price
  double maxAmountCalculator(double maxCrypto) {
    if (_crypto == null) return 0.0;

    double max = 0.0;
    if (isCryptoManSellTypeSelected()) {
      max = maxCrypto * _crypto!.cryptoManCurrencyPrice * _crypto!.dollarPrice;
    } else {
      max = switch (_cryptoOrderType.value) {
        OrderType.sellToIranicard =>
          maxCrypto *
              _crypto!.buyFromCustomerCurrencyPrice *
              _crypto!.dollarPrice,
        OrderType.buyFromIranicard =>
          maxCrypto *
              _crypto!.sellToCustomerCurrencyPrice *
              _crypto!.dollarPrice,
      };
    }

    return max;
  }

  // Crypto! to amount calculator
  void qtyToAmountCalculator({required bool isFromCalculator}) {
    //fetch selected crypto from calculator or trade
    _setSelectedCrypto(isFromCalculator);
    if (_selectedCrypto == null) return;

    var wageValue = calculatePriceMakerWage(
      value: _qtyController.text,
      isAmountToQty: false,
    );
    _priceMakerWage = wageValue;

    //use wage for buy and sell only in price info modal and invoice
    // the qty text field neither in buy nor sell, does not include wage
    if (_cryptoOrderType.value == OrderType.buyFromIranicard) {
      // wageValue = wageValue; //in case need to add wage into buy qtyTextField
      wageValue = 0;
    } else {
      // wageValue = -wageValue; //in case need to add wage into sell qtyTextField
      wageValue = 0;
    }

    var currencyPrice = getCurrentCurrencyPrice(
      isFromCalculator: isFromCalculator,
    );

    if (_qtyController.text.isNotEmpty) {
      String amount = TextsController().convertDigitsByLocale(
        (currencyPrice *
                    ((double.tryParse(_qtyValue) ?? 0) *
                        _selectedCrypto!.dollarPrice) +
                wageValue)
            .toToman(maxDigits: 0),
      );

      _rialController.text = amount.seRagham();
      _rialValue = amount;
      calculateFinalPrice();
    } else {
      //reset the values of rial and final price if the user clear the qty
      _rialController.text = '';
      _rialValue = nullString;
      _cryptoFinalPrice.value = '0';
    }
    update();
  }

  //amount to crypto calculator
  void amountToQtyCalculator({required bool isFromCalculator}) {
    //fetch selected crypto from calculator or trade
    _setSelectedCrypto(isFromCalculator);
    if (_selectedCrypto == null) return;

    var currencyPrice = getCurrentCurrencyPrice(
      isFromCalculator: isFromCalculator,
    );

    if (_rialController.text.isNotEmpty) {
      var rialValue = double.tryParse(_rialValue.toRial()) ?? 0;
      double cryptoAmount =
          rialValue / currencyPrice / _selectedCrypto!.dollarPrice;

      calculateWageAmountToQty();

      //remove trailing zeros and fix by numberOfAllowedDecimalDigits
      String cryptoValue = TextsController().convertDigitsByLocale(
        TextsController().removeTrailingZeros(
          (cryptoAmount).toStringAsFixed(_numberOfAllowedDecimalDigits),
        ),
      );

      if (isFromCalculator) {
        //set _calculatorQtyController as well
        _calculatorQtyController.text = cryptoValue.seRagham();
      }
      _qtyController.text = cryptoValue.seRagham();
      _qtyValue = cryptoValue.toEnglishDigit();
      calculateFinalPrice();
    } else {
      //reset the values of qty and final price if the user clear the qty
      _qtyController.text = '';
      _cryptoFinalPrice.value = '0';
    }
    update();
  }

  void calculateFinalPrice() {
    if (_crypto == null) return;

    //change rial price to english digit
    num totalPrice = DynamicConverter.toNumValue(_rialValue.toEnglishDigit());

    num price = 0;

    //if is buy from iranicard should add wage to final price
    if (_cryptoOrderType.value == OrderType.buyFromIranicard) {
      //calculate wage price based on toman
      String wageToToman = _priceMakerWage.toToman();

      //calculate price based on totalPrice + wage
      price = totalPrice + DynamicConverter.toNumValue(wageToToman);
    } else {
      price = totalPrice;
    }

    if (totalPrice != 0) {
      _cryptoFinalPrice.value = DynamicConverter.toStringValue(price);
    } else {
      _cryptoFinalPrice.value = '0';
    }
    update();
  }

  //calculate crypto Inventory base on rial Inventory tha user have in wallet
  Future<void> calculateCryptoInventory({
    required String symbol,
    required String balance,
  }) async {
    //get tether crypto details
    await tradeController
        .getCryptoDetails(symbol: symbol)
        .then((value) => _portfolioCrypto = value);

    if (_portfolioCrypto != null) {
      //use sellToCustomerCurrencyPrice to calculate the currency price
      String portfolioPrice = TextsController().convertDigitsByLocale(
        ((DynamicConverter.toNumValue(balance)) /
                (_portfolioCrypto!.sellToCustomerCurrencyPrice *
                    _portfolioCrypto!.dollarPrice))
            .toStringAsFixed(3),
      );

      String price = TextsController().convertDigitsByLocale(
        portfolioPrice.customSeRagham(),
      );

      if (portfolioPrice != '' && portfolioPrice != nullString) {
        _portfolioCryptoPrice.value = price;
      } else {
        _portfolioCryptoPrice.value = '0';
      }
    } else {
      _portfolioCryptoPrice.value = '0';
    }
  }

  //calculate wage based on price form of each OrderTypes
  double calculatePriceMakerWage({
    required String value,
    required bool isAmountToQty,
  }) {
    if (_crypto == null) return 0.0;
    if (value.isEmpty) return 0.0;
    if (!_crypto!.isPriceMakerActive) return 0.0;

    PriceForm? selectedPriceForm;

    //if cryptoMan is the selected sell type, using cryptoManPriceForm
    if (isCryptoManSellTypeSelected()) {
      selectedPriceForm = _crypto!.cryptoManPriceForm;
    } else {
      selectedPriceForm = switch (_cryptoOrderType.value) {
        OrderType.sellToIranicard => _crypto!.buyFromCustomerPriceForm,
        OrderType.buyFromIranicard => _crypto!.sellToCustomerPriceForm,
      };
    }

    if (selectedPriceForm == null) return 0.0;

    num fixedWage = 0;
    num percentWage = 0;
    final conditions = selectedPriceForm.priceFormElement.conditions;

    num userPriceConvertedToBaseCurrency =
        selectedPriceForm.baseCurrencyPrice != null
        ? isAmountToQty
              ? (double.tryParse(value.toEnglishDigit().removeSeRagham()) ??
                        0) /
                    selectedPriceForm.baseCurrencyPrice!
              : (double.tryParse(value.toEnglishDigit().removeSeRagham()) ??
                        0) *
                    _crypto!.dollarPrice
        : 1.0;

    for (var condition in conditions) {
      if (condition.element == 'price') {
        if (userPriceConvertedToBaseCurrency >= condition.from &&
            userPriceConvertedToBaseCurrency < condition.to) {
          if (condition.wageType == 'fixed') {
            fixedWage += condition.value;
          } else if (condition.wageType == 'percent') {
            percentWage +=
                (condition.value / 100) * userPriceConvertedToBaseCurrency;
          }
        }
      }
    }

    return isAmountToQty
        ? ((fixedWage + percentWage).toDouble()) / _crypto!.dollarPrice
        : ((fixedWage + percentWage).toDouble()) *
              selectedPriceForm.baseCurrencyPrice!;
  }

  void calculateWageAmountToQty({
    //when need to calculate value that not equivalent to rial (e.g in all stock value button)
    String? inputValue,
  }) {
    if (_crypto == null) return;

    var wageValue = calculatePriceMakerWage(
      value: inputValue ?? _rialValue,
      isAmountToQty: true,
    );

    double wageValueInRial;

    if (isCryptoManSellTypeSelected()) {
      wageValueInRial =
          wageValue * _crypto!.dollarPrice * _crypto!.cryptoManCurrencyPrice;
    } else {
      wageValueInRial = switch (_cryptoOrderType.value) {
        OrderType.sellToIranicard =>
          wageValue *
              _crypto!.dollarPrice *
              _crypto!.buyFromCustomerCurrencyPrice,
        OrderType.buyFromIranicard =>
          wageValue *
              _crypto!.dollarPrice *
              _crypto!.sellToCustomerCurrencyPrice,
      };
    }

    _priceMakerWage = wageValueInRial;
  }

  //return default network base on api
  //* Buy from Iranicard → withdrawal.networks
  //* Sell to Iranicard → deposit.networks
  CryptoNetwork? getTargetCustodialDefaultNetwork() {
    //remove exiting value
    _defaultCustodialWalletNetwork = null;

    if (_crypto != null && tradeController.defaultNetwork != null) {
      if (_cryptoOrderType.value == OrderType.sellToIranicard) {
        //if sell to iranicard get networks from deposit network
        _defaultCustodialWalletNetwork = _crypto!
            .custodialWallet
            .deposit
            .networks
            .firstWhereOrNull(
              (item) => item.network == tradeController.defaultNetwork!.symbol,
            );
      } else if (_cryptoOrderType.value == OrderType.buyFromIranicard) {
        //if buy from iranicard get networks from withdraw network
        _defaultCustodialWalletNetwork = _crypto!
            .custodialWallet
            .withdrawal
            .networks
            .firstWhereOrNull(
              (item) => item.network == tradeController.defaultNetwork!.symbol,
            );
      }
    }
    return _defaultCustodialWalletNetwork;
  }

  CryptoNetwork? calculateSelectedNetwork({bool isFromCalculator = false}) {
    //fetch selected crypto from calculator or trade
    _setSelectedCrypto(isFromCalculator);
    if (_selectedCrypto == null) return null;

    CryptoNetwork? selectedNetwork;

    if (_isSellToCustodialWalletActive &&
        _selectedSellType.value == SelectedSellType.custodialSell) {
      selectedNetwork =
          _defaultCustodialWalletNetwork ??
          _selectedCrypto!.custodialWallet.deposit.networks.first;
    } else if (_isTransferToCustodialWalletActive &&
        _selectedBuyType == SelectedBuyType.custodialBuy) {
      selectedNetwork =
          _defaultCustodialWalletNetwork ??
          _selectedCrypto!.custodialWallet.withdrawal.networks.first;
    } else {
      if (isCryptoManSellTypeSelected()) {
        selectedNetwork =
            _selectedCrypto!.cryptoManNetworks[_selectedNetworkIndex];
      } else {
        switch (_cryptoOrderType.value) {
          case OrderType.buyFromIranicard:
            selectedNetwork = _selectedCrypto!
                .buyFromIraniCardNetworks[_selectedNetworkIndex];
          case OrderType.sellToIranicard:
            selectedNetwork =
                _selectedCrypto!.sellToIraniCardNetworks[_selectedNetworkIndex];
        }
      }
    }
    return selectedNetwork;
  }

  void requestForPrice({
    required bool isQtyToAmount,
    required bool isFromCalculator,
  }) async {
    //fetch selected crypto from calculator or trade
    _setSelectedCrypto(isFromCalculator);
    if (_selectedCrypto == null) return null;

    // show error and return if no network where selected
    if (_selectedNetworkIndex == -1) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_choose_network'.tr,
        type: SnackBarType.fail,
      );
      return;
    }
    isQtyToAmount
        ? _isPriceAmountLoading.value = true
        : _isQtyAmountLoading.value = true;

    update();

    num currencyPrice = getCurrentCurrencyPrice(
      isFromCalculator: isFromCalculator,
    );

    //fill request for price values
    RequestForPrice data = RequestForPrice(
      isQtyToAmount: isQtyToAmount,
      orderType: _cryptoOrderType.value,
      selectedCurrency: _selectedCrypto!.symbol,
      selectedNetwork: calculateSelectedNetwork(
        isFromCalculator: isFromCalculator,
      )?.network,
      qtyAmount: isQtyToAmount ? _qtyValue.toString() : null,
      priceAmount: isQtyToAmount
          ? null
          : DynamicConverter.toStringValue(
              DynamicConverter.toNumValue(_rialValue.toRial()) / currencyPrice,
            ),
    );

    await tradeController.getAmountOrCrypto(requestForPrice: data).then((
      response,
    ) {
      if (response.$1) {
        if (response.$2 != null) {
          // need to update price amount
          if (isQtyToAmount) {
            double newAmount =
                (double.tryParse(response.$2!) ?? 0) * currencyPrice;

            final value =
                ((double.tryParse(response.$2!) ?? 0) /
                        _selectedCrypto!.dollarPrice)
                    .toString();

            var wageValue = calculatePriceMakerWage(
              value: value,
              isAmountToQty: false,
            );
            _priceMakerWage = wageValue;

            //do not use wage for sellToCustomer in UI but it will be shown in the invoice
            if (_cryptoOrderType.value == OrderType.buyFromIranicard) {
              wageValue = 0;
            } else {
              wageValue = -wageValue;
            }

            String amount = TextsController().convertDigitsByLocale(
              (newAmount + wageValue).toInt().toToman(maxDigits: 0),
            );
            _rialController.text = amount.seRagham();
            _rialValue = amount;
            calculateFinalPrice();
            //need to update _crypto amount
          } else {
            double newCrypto = double.tryParse(response.$2!) ?? 0;

            calculateWageAmountToQty();
            String cryptoVal = TextsController().convertDigitsByLocale(
              TextsController().removeTrailingZeros(
                (newCrypto).toStringAsFixed(_numberOfAllowedDecimalDigits),
              ),
            );

            _qtyController.text = cryptoVal.seRagham();
            if (isFromCalculator) {
              _calculatorQtyController.text = cryptoVal.seRagham();
            }
            _qtyValue = cryptoVal;
          }

          needToShowLackOfInventory();
        } else {
          showSnackBar(
            title: 'error'.tr,
            message: tradeController.apiMessage,
            type: SnackBarType.fail,
          );
        }
        if (response.$3 != null) {
          //update dollar price of the currency with the new provided price
          _selectedCrypto!.dollarPrice = double.tryParse(response.$3!) ?? 0;
        }
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: tradeController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });

    isQtyToAmount
        ? _isPriceAmountLoading.value = false
        : _isQtyAmountLoading.value = false;
    update();
  }

  //crypto validator error
  String? cryptoValidator() {
    String value = _qtyController.text;
    value = value.toEnglishDigit().removeSeRagham();
    if (value.isEmpty) {
      return null;
    } else if (double.tryParse(value) != null &&
        double.tryParse(value)! < _minQty) {
      return 'minimum_price'.trParams({
        'minPrice': TextsController().convertDigitsByLocale(
          TextsController().removeTrailingZeros(_minQty.toStringAsFixed(4)),
        ),
        'symbol': _crypto!.symbol,
      });
    } else if (double.tryParse(value) != null &&
        double.tryParse(value)! > _maxQty) {
      return 'maximum_price'.trParams({
        'maxPrice': TextsController().convertDigitsByLocale(
          TextsController().removeTrailingZeros(_maxQty.toStringAsFixed(4)),
        ),
        'symbol': _crypto!.symbol,
      });
    } else if ((TextsController().decimalCount(
              DynamicConverter.toNumValue(value),
            ) ??
            0) >
        _numberOfAllowedDecimalDigits) {
      return 'maximum_decimal'.trParams({
        'maxDecimal': TextsController().convertDigitsByLocale(
          _numberOfAllowedDecimalDigits.toString(),
        ),
      });
    }
    return null;
  }

  void setQtyControllerText(String value, {bool isFromCalculator = false}) {
    //convert number by local
    String formattedNumber = TextsController()
        .convertDigitsByLocale(value)
        .customSeRagham();

    _qtyController.text = formattedNumber;

    //set crypto value in controller
    _qtyValue = formattedNumber.toEnglishDigit().removeSeRagham();

    //Move cursor to the end of the text
    _qtyController.selection = TextSelection.fromPosition(
      TextPosition(offset: formattedNumber.length),
    );

    !_needRequestForPrice
        ? qtyToAmountCalculator(isFromCalculator: isFromCalculator)
        : EasyDebounce.debounce(
            'qtyToAmount',
            const Duration(milliseconds: 500),
            () {
              if (value != '') {
                //handle selected network for orderbook crypto
                handleSelectedInitialNetworkForOrderBookCrypto(
                  isFromCalculator: isFromCalculator,
                  targetCrypto: isFromCalculator ? _calculatorCrypto : _crypto,
                );
                //get price from api
                requestForPrice(
                  isQtyToAmount: true,
                  isFromCalculator: isFromCalculator,
                );
              }
            },
          );

    //calculate final price
    calculateFinalPrice();
  }

  void setRialControllerText(String value, {bool isFromCalculator = false}) {
    //convert number by local
    String formattedNumber = TextsController()
        .convertDigitsByLocale(value)
        .customSeRagham();

    _rialController.text = formattedNumber;

    //set crypto value in controller
    _rialValue = formattedNumber.toEnglishDigit().removeSeRagham();

    //Move cursor to the end of the text
    _rialController.selection = TextSelection.fromPosition(
      TextPosition(offset: formattedNumber.length),
    );

    !_needRequestForPrice
        ? amountToQtyCalculator(isFromCalculator: isFromCalculator)
        : EasyDebounce.debounce(
            'amountToQty',
            const Duration(milliseconds: 500),
            () {
              if (value != '') {
                //handle selected network for orderbook crypto
                handleSelectedInitialNetworkForOrderBookCrypto(
                  isFromCalculator: isFromCalculator,
                  targetCrypto: isFromCalculator ? _calculatorCrypto : _crypto,
                );
                //get qty from api
                requestForPrice(
                  isQtyToAmount: false,
                  isFromCalculator: isFromCalculator,
                );
              }
            },
          );

    //calculate final price
    calculateFinalPrice();
  }

  //this request use in this situation:
  //1. if selected crypto hasn't custodial; navigate user to
  // `crypto wallet screen` then use this request to pre save order

  //2. if selected crypto has custodial wallet; don't navigate user to
  // `crypto wallet screen`. and just try to call this method

  Future<bool> requestForSaveOrder({
    String? transactionLink,
    //this is for tether_10
    bool calculateNetwork = true,
  }) async {
    _isSaveOrderLoading.value = true;
    final result = Completer<bool>();

    if (_cryptoOrderType.value == OrderType.sellToIranicard) {
      bool saveOrderResult = await _preSaveOrder(
        transactionLink: transactionLink,
      );
      result.complete(saveOrderResult);
    } else {
      //create data(url parameters) for `createBuyCryptoOperation` api
      BuyCryptoOperation operationParams = BuyCryptoOperation(
        quoteCurrency: _crypto!.symbol,
        minTradeAmount: _crypto!.binanceMinTrade,
        quoteNetwork: calculateNetwork
            ? calculateSelectedNetwork()?.network ?? ""
            : tradeController.defaultNetwork?.symbol ?? "",
        quoteQuantity:
            num.tryParse(
              _qtyController.text.removeSeRagham().toEnglishDigit(),
            ) ??
            0,
        quoteTag:
            _hasCustodial && _selectedBuyType == SelectedBuyType.custodialBuy
            ? null
            : _walletMemoTagTextEditingController.text,
        quoteAddress:
            _hasCustodial && _selectedBuyType == SelectedBuyType.custodialBuy
            ? custodialSlug
            : _walletAddressTextEditingController.text,
      );

      //send first request to get operation id
      bool isSuccess = await tradeController.createBuyCryptoOperation(
        operationParams,
      );
      if (!isSuccess) {
        showSnackBar(
          title: 'error'.tr,
          message: tradeController.apiMessage,
          type: SnackBarType.fail,
        );
        result.complete(false);
      } else {
        //createBuyCryptoOperation is success
        if (tradeController.operationId != 0) {
          //send `operation info` request if operationId not zero
          bool isSuccess = await tradeController.operationInfo(
            tradeController.operationId,
          );
          if (!isSuccess) {
            showSnackBar(
              title: 'error'.tr,
              message: tradeController.apiMessage,
              type: SnackBarType.fail,
            );

            result.complete(false);
          } else {
            //success `operation info` request - send third request
            if (tradeController.operationInfoDetails != null) {
              bool saveOrderResult = await _preSaveOrder(
                calculateNetwork: calculateNetwork,
              );
              result.complete(saveOrderResult);
            } else {
              showSnackBar(
                title: 'error'.tr,
                message: 'error_occurred'.tr,
                type: SnackBarType.fail,
              );
              result.complete(false);
            }
          }
        } else {
          showSnackBar(
            title: 'error'.tr,
            message: 'error_occurred'.tr,
            type: SnackBarType.fail,
          );
          result.complete(false);
        }
      }
    }

    _isSaveOrderLoading.value = false;
    return result.future;
  }

  Future<bool> _preSaveOrder({
    String? transactionLink = '',
    //this is for tether_10
    bool calculateNetwork = true,
  }) async {
    SaveOrder? orderParams;
    final result = Completer<bool>();

    //create data for `saveOrder` api
    switch (_cryptoOrderType.value) {
      case OrderType.buyFromIranicard:
        {
          orderParams = SaveOrder(
            productId: _crypto!.id,
            operationId: tradeController.operationId,
            network: calculateNetwork
                ? calculateSelectedNetwork()?.network ?? ""
                : tradeController.defaultNetwork?.symbol ?? "",
            networkName: calculateNetwork
                ? calculateSelectedNetwork()?.name ?? ""
                : tradeController.defaultNetwork?.name ?? "",
            type: TextsController().camelCaseToUnderscore(
              _cryptoOrderType.value.name,
            ),
            quantity: DynamicConverter.toNumValue(
              _qtyController.text.removeSeRagham().toEnglishDigit(),
            ),
            walletTag:
                _hasCustodial &&
                    _selectedBuyType == SelectedBuyType.custodialBuy
                ? null
                : _walletMemoTagTextEditingController.text,
            totalPrice: _cryptoFinalPrice.value
                .removeSeRagham()
                .toEnglishDigit(),
            wallet:
                _hasCustodial &&
                    _selectedBuyType == SelectedBuyType.custodialBuy
                ? custodialSlug
                : _walletAddressTextEditingController.text,
            percent: tradeController.operationInfoDetails?.withdrawPercent,
          );
        }
      case OrderType.sellToIranicard:
        {
          orderParams = SaveOrder(
            productId: _crypto!.id,
            transactionLink: transactionLink,
            operationId: tradeController.operationId,
            network: calculateSelectedNetwork()?.network ?? "",
            networkName: calculateSelectedNetwork()?.name ?? "",
            type: TextsController().camelCaseToUnderscore(
              _cryptoOrderType.value.name,
            ),
            quantity: DynamicConverter.toNumValue(
              _qtyController.text.removeSeRagham().toEnglishDigit(),
            ),
            walletAddress:
                tradeController.depositAddressResponse?.walletAddress ?? "",
            walletName:
                tradeController.depositAddressResponse?.walletName ?? "",
            totalPrice: _cryptoFinalPrice.value
                .removeSeRagham()
                .toEnglishDigit(),
            percent: tradeController.depositAddressResponse?.depositPercent,
            settlementBillByWallet: _depositSellToWallet.value,
          );
        }
    }

    await tradeController
        .saveOrder(bodyData: orderParams, orderType: _cryptoOrderType.value)
        .then((isSuccess) {
          if (!isSuccess) {
            showSnackBar(
              title: 'error'.tr,
              message: tradeController.apiMessage,
              type: SnackBarType.fail,
            );
            result.complete(false);
          } else {
            result.complete(true);
          }
        });
    return result.future;
  }

  //fetch selected crypto from calculator or trade
  void _setSelectedCrypto(bool isFromCalculator) {
    if (isFromCalculator && _calculatorCrypto != null) {
      _selectedCrypto = _calculatorCrypto;
    } else {
      _selectedCrypto = _crypto;
    }
  }

  //calculate selected network base on order book status
  void handleSelectedInitialNetworkForOrderBookCrypto({
    required bool isFromCalculator,
    required Crypto? targetCrypto,
  }) {
    if (targetCrypto == null) {
      return;
    }

    //if either come from calculator or need set initial network
    if (isFromCalculator || needSetInitialNetwork) {
      switch (_cryptoOrderType.value) {
        case OrderType.buyFromIranicard:
          //fill setSelectedNetworkIndex
          _selectedNetworkIndex = targetCrypto.buyFromIraniCardNetworks
              .indexWhere((item) => item.withdrawEnable == true);
          //fill selectedNetwork value
          if (_selectedNetworkIndex > 0) {
            _selectedNetwork.value =
                targetCrypto.buyFromIraniCardNetworks[_selectedNetworkIndex];
          }
          break;
        case OrderType.sellToIranicard:
          _selectedNetworkIndex = targetCrypto.sellToIraniCardNetworks
              .indexWhere((item) => item.depositEnable == true);
          //fill selectedNetwork value
          if (_selectedNetworkIndex > 0) {
            _selectedNetwork.value =
                targetCrypto.sellToIraniCardNetworks[_selectedNetworkIndex];
          }
          break;
      }
    }
  }

  // Different between entered value and wallet balance
  Future<void> needToShowLackOfInventory({
    bool needRequestBalance = false,
  }) async {
    if (needRequestBalance) {
      //Fetch wallet balance to get total wallet balance
      await walletController.getWalletDetails();
    }

    //Calculate minimum and maximum of price and qty for crypto
    needToShowWalletBalanceSection();

    //Remove previous value
    _lackOfInventory.value = nullString;

    //The value which user want to buy
    num enteredRial = DynamicConverter.toNumValue(
      _cryptoFinalPrice.value.removeSeRagham().toEnglishDigit(),
    );

    //User wallet balance
    num userWalletBalance = DynamicConverter.toNumValue(
      _specificWalletBalance.value.toToman(),
    );

    //If user balance less than entered value
    if ((enteredRial > userWalletBalance) &&
        _cryptoOrderType.value == OrderType.buyFromIranicard) {
      num calculatedValue =
          DynamicConverter.toNumValue(enteredRial) -
          DynamicConverter.toNumValue(userWalletBalance);

      _lackOfInventory.value = calculatedValue.toString();
    } else {
      _lackOfInventory.value = nullString;
    }
  }

  Future<void> fillSaveOrderValue(SaveOrder saveOrder) async {
    _saveOrderParams = saveOrder;

    if (_saveOrderParams != null) {
      _selectedNetworkIndex = _crypto!.buyFromIraniCardNetworks.indexWhere(
        (item) => item.network == _saveOrderParams!.network,
      );

      _qtyController.text = _saveOrderParams!.quantity.toString();
      setQtyControllerText(_saveOrderParams!.quantity.toString());

      // check for lack of wallet
      await needToShowLackOfInventory(needRequestBalance: true);
    }
    _saveOrderParams = null;

    update();
  }

  Future<void> handleSellButtonPressed(BuildContext context) async {
    if (_selectedSellType.value == SelectedSellType.custodialSell) {
      await _createCustodialOperation(context);
    }
  }

  Future<void> _createCustodialOperation(BuildContext context) async {
    _isSaveOrderLoading.value = true;

    var selectedNetwork = calculateSelectedNetwork();

    if (selectedNetwork == null) {
      debugPrint('selected custodial network is null');
      _isSaveOrderLoading.value = false;
      return;
    }
    //Sell crypto operation body data
    SellCryptoOperation bodyData = SellCryptoOperation(
      symbol: _crypto!.symbol,
      amount: double.tryParse(_qtyValue) ?? 0.0,
      network: calculateSelectedNetwork()!.network,
      settlementByWallet: _depositSellToWallet.value,
    );

    await tradeController.createSellWithCustodialWallet(bodyData).then((
      isSuccess,
    ) async {
      if (isSuccess) {
        if (tradeController.traceCode != null && context.mounted) {
          const CustomModalBottomSheet(
            enableDrag: true,
            isDismissible: false,
            bottomSheetModal: OtpModal(purchaseType: PurchaseType.sell),
          ).openBottomSheet(context: context);
        } else {
          showSnackBar(
            title: 'error'.tr,
            message: 'error_occurred'.tr,
            type: SnackBarType.fail,
          );
        }
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: tradeController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });

    _isSaveOrderLoading.value = false;
  }

  void removePollingService() => cryptoPollingService == null;
}
