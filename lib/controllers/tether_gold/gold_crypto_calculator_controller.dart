// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../res/key/all_controllers_key.dart';
import '../crypto/crypto_calculator_controller.dart';
import '../utils/text_controller.dart';
import '/../models/crypto/crypto.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/order_type.dart';

//Hint for this calculation logic

//1 XAUT ->  31.1034768; Gram 24 Ayar
//24 Ayar -> 0.75 18 Ayar

//GOLD QTY to TOMAN:  1(qty) * 0.75 / 31.1034768 * 138000(price) * 4344(dollarPrice)
//Toman to GOLD QTY:  10000000(rial) / 138000 / 4344 * 31.10347 / 0.75

class GoldCryptoCalculatorController extends GetxController {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  final String _defaultCrypto = 'XAUT';
  final double _oneGramPerXAUT = 0.0241125;
  final double _gramPerXAUT = 31.1034768;
  final TextEditingController _calculatorQtyController =
      TextEditingController();
  final TextEditingController _rialController = TextEditingController();
  final Rx<OrderType> _cryptoOrderType = OrderType.buyFromIranicard.obs;
  TabController? _calculatorTabController;
  Crypto? _selectedCrypto;

  //all getter
  String get defaultCrypto => _defaultCrypto;

  double get oneGramPerXAUT => _oneGramPerXAUT;

  double get gramPerXAUT => _gramPerXAUT;

  TextEditingController get calculatorQtyController => _calculatorQtyController;

  TextEditingController get rialController => _rialController;

  Rx<OrderType> get cryptoOrderType => _cryptoOrderType;

  TabController? get calculatorTabController => _calculatorTabController;

  Crypto? get selectedCrypto => _selectedCrypto;

  //all setter
  void setSelectedCrypto(Crypto? value) {
    _selectedCrypto = value;
    setCalculatorCrypto();
  }

  void setCalculatorCrypto() {
    if (_selectedCrypto != null) {
      cryptoCalculatorController.setCryptoCalculator = _selectedCrypto!;
    }
  }

  set setCryptoOrderType(OrderType value) => _cryptoOrderType.value = value;

  set setCalculatorTabController(TabController value) =>
      _calculatorTabController = value;

  Future<void> fillValueFromCalculator() async {
    //Set selected tab based on the type
    cryptoCalculatorController.setSelectedTab(
      index: _cryptoOrderType.value == OrderType.buyFromIranicard ? 0 : 1,
    );

    //Set cryptoCalculator to normal crypto for usage in trade screen
    cryptoCalculatorController.initialCryptoDetails(
      cryptoCalculatorController.calculatorCrypto!,
    );

    String xaut =
        (_calculatorQtyController.text
                    .removeSeRagham()
                    .toEnglishDigit()
                    .toNumValue() *
                _oneGramPerXAUT)
            .toStringAsFixed(
              TextsController().decimalCount(
                    cryptoCalculatorController.minQtyCalculator(),
                  ) ??
                  0,
            );

    //Set Qty value
    cryptoCalculatorController.setQtyControllerText(
      xaut,
      isFromCalculator: true,
    );

    //Calculate lake of inventory
    cryptoCalculatorController.needToShowLackOfInventory(
      needRequestBalance: true,
    );
  }

  //Clear text controller value if network change
  void clearCalculatorFormData() {
    setGoldQtyControllerText('');
    setGoldRialControllerText('');
  }

  num getCurrentCurrencyPrice() {
    if (_selectedCrypto == null) null;

    return switch (_cryptoOrderType.value) {
      OrderType.sellToIranicard =>
        _selectedCrypto!.buyFromCustomerCurrencyPrice,
      OrderType.buyFromIranicard =>
        _selectedCrypto!.sellToCustomerCurrencyPrice,
    };
  }

  void setGoldRialControllerText(String value) {
    //convert number by local
    String formattedNumber = TextsController()
        .convertDigitsByLocale(value)
        .customSeRagham();

    _rialController.text = formattedNumber;

    //Move cursor to the end of the text
    _rialController.selection = TextSelection.fromPosition(
      TextPosition(offset: formattedNumber.length),
    );

    String rialValue = formattedNumber.toEnglishDigit().removeSeRagham();

    if (_selectedCrypto == null) return;

    var currencyPrice = getCurrentCurrencyPrice();

    if (_rialController.text.isNotEmpty) {
      double qtyAmount =
          rialValue.toRial(maxDigits: 0).toNumValue() /
          currencyPrice /
          _selectedCrypto!.dollarPrice *
          _gramPerXAUT /
          0.75;

      //remove trailing zeros and fix by numberOfAllowedDecimalDigits
      String cryptoValue = TextsController()
          .convertDigitsByLocale(
            TextsController().removeTrailingZeros(qtyAmount.toStringAsFixed(5)),
          )
          .seRagham();

      _calculatorQtyController.text = cryptoValue;
    } else {
      //reset the values of qty if the user clear the rial
      _calculatorQtyController.text = '';
    }
  }

  void setGoldQtyControllerText(String value) {
    //convert number by local
    String formattedNumber = TextsController()
        .convertDigitsByLocale(value)
        .customSeRagham();

    _calculatorQtyController.text = formattedNumber;

    //Move cursor to the end of the text
    _calculatorQtyController.selection = TextSelection.fromPosition(
      TextPosition(offset: formattedNumber.length),
    );

    String qtyValue = formattedNumber.toEnglishDigit().removeSeRagham();

    if (_selectedCrypto == null) return;

    var currencyPrice = getCurrentCurrencyPrice();

    if (_calculatorQtyController.text.isNotEmpty) {
      String amount = TextsController()
          .convertDigitsByLocale(
            (qtyValue.toNumValue() *
                    0.75 /
                    _gramPerXAUT *
                    _selectedCrypto!.dollarPrice *
                    currencyPrice)
                .toToman(maxDigits: 0),
          )
          .seRagham();
      _rialController.text = amount;
    } else {
      //reset the values of rial if the user clear the qty
      _rialController.text = '';
    }
  }
}
