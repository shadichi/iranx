// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../common/spin_kit_three_bounce.dart';
import '../../wallet/all_stock_section.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/textfield/custom_text_form_field.dart';
import 'crypto_min_max_section.dart';

class CryptoAmountSection extends StatefulWidget {
  const CryptoAmountSection({super.key});

  @override
  State<CryptoAmountSection> createState() => _CryptoAmountSectionState();
}

class _CryptoAmountSectionState extends State<CryptoAmountSection> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  void _handleAllStockValue() {
    String walletBalance =
        cryptoCalculatorController.walletController.rialWalletBalance.value;

    _calculateAllStockValue(walletBalance);
    cryptoCalculatorController.isAllStockButtonUsed = true;

    // Update Ui
    setState(() {});
  }

  /// Calculates the total available stock value after deducting wage/fees.
  ///
  /// Steps:
  /// 1. Convert the input balance (string) into a numeric value.
  /// 2. Calculate the wage (fee) based on the input balance.
  /// 3. Ensure the wage does not exceed the wallet balance.
  ///    - If it does, set wallet balance to `0`.
  ///    - Otherwise, subtract the wage from the wallet balance.
  /// 4. Update the rial controller with the adjusted balance (converted to Toman).
  /// 5. Also update the rial controller text with localized, formatted digits.
  /// 6. Trigger a UI rebuild with `setState()`.
  void _calculateAllStockValue(String balance) {
    // Convert balance string to numeric value
    num walletBalance = DynamicConverter.toNumValue(balance);

    // Calculate wage based on the original wallet balance
    cryptoCalculatorController.calculateWageAmountToQty(inputValue: balance);

    // Prevent wage from exceeding the wallet balance
    if (cryptoCalculatorController.priceMakerWage > walletBalance) {
      walletBalance = 0;
    } else {
      walletBalance -= cryptoCalculatorController.priceMakerWage;
    }

    // Update rial controller with adjusted balance (in Toman)
    cryptoCalculatorController.setRialControllerText(walletBalance.toToman());

    // Update rial controller text with localized formatting
    cryptoCalculatorController.rialController.text = TextsController()
        .convertDigitsByLocale(balance.toToman())
        .customSeRagham();

    // Refresh UI
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => CustomTextFormField(
            labelText: 'crypto_amount'.trParams({
              'name': cryptoCalculatorController.crypto?.nameFa ?? '',
            }),
            controller: cryptoCalculatorController.qtyController,
            parentContext: context,
            inputFormatters: [
              CustomInputFormatter(
                cryptoCalculatorController.numberOfAllowedDecimalDigits,
              ),
            ],
            scrollPadding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 300,
            ),
            enabled:
                !cryptoCalculatorController.isQtyAmountLoading.value &&
                !cryptoCalculatorController.productHasStock &&
                cryptoCalculatorController.isSelectedTradeActive,
            errorText: cryptoCalculatorController.cryptoValidator(),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffixIcon: Padding(
              padding: globalMargin * 4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  cryptoCalculatorController.isPriceAmountLoading.value ||
                          cryptoCalculatorController
                                  .cryptoPollingService
                                  ?.isPollingLoading
                                  .value ==
                              true
                      ? SpinKitThreeBounce(
                          color: theme.colorScheme.primary,
                          size: 12,
                        )
                      : Text(
                          cryptoCalculatorController.crypto?.symbol ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                ],
              ),
            ),
            onChanged: (value) {
              setState(() {
                cryptoCalculatorController.setQtyControllerText(value);
              });
              cryptoCalculatorController.needToShowLackOfInventory();
            },
          ),
        ),
        const SizedBox(height: 5),
        CryptoMinMaxSection(
          cryptoName: cryptoCalculatorController.crypto?.nameFa,
        ),
        const SizedBox(height: 24),
        Obx(
          () => CustomTextFormField(
            labelText: 'toman_equivalent'.tr,
            controller: cryptoCalculatorController.rialController,
            parentContext: context,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                //only english digit and decimal point: RegExp(r'^(\d+)?\.?\d{0,8}'),
                //persian and english number and comma
                RegExp(r'^([۰-۹\d]+,)?[۰-۹\d]*(?:,[۰-۹\d]+)*'),
              ),
            ],
            scrollPadding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 200,
            ),
            enabled:
                !cryptoCalculatorController.isPriceAmountLoading.value &&
                !cryptoCalculatorController.productHasStock &&
                cryptoCalculatorController.isSelectedTradeActive,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (cryptoCalculatorController.isQtyAmountLoading.value ||
                    cryptoCalculatorController
                        .walletController
                        .isWalletLoading
                        .value) ...[
                  SpinKitThreeBounce(
                    size: 12,
                    color: theme.colorScheme.primary,
                  ),
                ] else ...[
                  if (cryptoCalculatorController.cryptoOrderType.value ==
                          OrderType.buyFromIranicard &&
                      cryptoCalculatorController.authController.isAuth) ...[
                    AllStockSection(
                      onStockTap: _handleAllStockValue,
                      balance: DynamicConverter.toNumValue(
                        cryptoCalculatorController
                            .walletController
                            .rialWalletBalance
                            .value,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'toman'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ],
            ),
            onChanged: (value) {
              setState(() {
                cryptoCalculatorController.setRialControllerText(value);
              });
              cryptoCalculatorController.needToShowLackOfInventory();
            },
          ),
        ),
        const SizedBox(height: 5),
        const CryptoMinMaxSection(),
      ],
    );
  }
}
