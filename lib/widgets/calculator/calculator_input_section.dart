// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/text_controller.dart';
import '../../res/iconsax.dart';
import '../common/spin_kit_three_bounce.dart';
import '../crypto/crypto_list_modal.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/textfield/custom_text_field.dart';

class CalculatorInputSection extends StatefulWidget {
  final Function(dynamic)? actionOnCloseModal;

  const CalculatorInputSection({super.key, this.actionOnCloseModal});

  @override
  State<CalculatorInputSection> createState() => _CalculatorInputSectionState();
}

class _CalculatorInputSectionState extends State<CalculatorInputSection> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  void _navigateToTradeScreen() {
    if (cryptoCalculatorController.calculatorCrypto != null) {
      //set trade order type from calculator order type
      cryptoCalculatorController.setCryptoOrderType =
          cryptoCalculatorController.calculatorOrderType.value;

      //Set controller value
      cryptoCalculatorController.fillValueFromCalculator();

      //Navigate to trade screen
      AppNavigator.go(
        route:
            "/${RoutesName.tradeScreen}/${cryptoCalculatorController.calculatorCrypto?.symbol}",
        extra: {
          'source': AppNavigator.getCurrentUrl(),
          'isComeFromCalculator': 'true',
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      // Should call this because first time min/max did not calculated
      cryptoCalculatorController.minMaxCalculator();
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    num oneUnitCurrencyPrice = cryptoCalculatorController
        .calculateOneUnitCurrencyPrice(
          crypto: cryptoCalculatorController.calculatorCrypto,
          orderType: cryptoCalculatorController.calculatorOrderType.value,
        );
    //default coin is USDT
    return GetBuilder(
      init: cryptoCalculatorController,
      builder: (_) {
        return Padding(
          padding: globalMargin * 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                cryptoCalculatorController.calculatorOrderType.value ==
                        OrderType.buyFromIranicard
                    ? 'buy'.tr
                    : 'sell'.tr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => CustomTextField(
                  controller:
                      cryptoCalculatorController.calculatorQtyController,
                  parentContext: context,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: 'amount_to'.trParams({
                      'currency':
                          cryptoCalculatorController.calculatorCrypto == null
                          ? ''
                          : cryptoCalculatorController.calculatorCrypto!.symbol,
                    }),
                    hintTextDirection: TextDirection.ltr,
                    hintStyle: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outlineVariant,
                      fontWeight: FontWeight.w400,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: kIsWeb ? 20.5 : 16.5,
                      horizontal: 16,
                    ),
                    counterText: '',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    prefixIcon: InkWell(
                      onTap: () {
                        CustomModalBottomSheet(
                          bottomSheetModal: const CryptoListModal(),
                          bottomSafeArea: false,
                          enableDrag: false,
                          actionOnCloseModal: (value) {
                            if (widget.actionOnCloseModal != null) {
                              widget.actionOnCloseModal!(value);
                            }
                          },
                        ).openBottomSheet(context: context);
                      },
                      child: FractionallySizedBox(
                        widthFactor: 0.5,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const SizedBox(width: 12),
                                  if (cryptoCalculatorController
                                          .calculatorCrypto !=
                                      null) ...[
                                    CustomCachedNetworkImage(
                                      width: 24,
                                      imageUrl: cryptoCalculatorController
                                          .calculatorCrypto!
                                          .imageUrl,
                                    ),
                                  ],
                                  const SizedBox(width: 8),
                                  if (cryptoCalculatorController
                                          .calculatorCrypto !=
                                      null) ...[
                                    Flexible(
                                      child: Text(
                                        cryptoCalculatorController
                                            .calculatorCrypto!
                                            .nameFa,
                                        style: theme.textTheme.bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ],
                              ),
                            ),
                            Icon(
                              size: 16,
                              Iconsax.arrow_down_1_linear,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 1,
                              height: 55,
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    prefixIconColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  onChanged: (value) {
                    setState(() {
                      cryptoCalculatorController.setQtyControllerText(
                        value,
                        isFromCalculator: true,
                      );
                    });
                  },
                  enabled: !cryptoCalculatorController.isQtyAmountLoading.value,
                  inputFormatters: [
                    CustomInputFormatter(
                      tradeController.defaultNumberOfAllowedDecimalDigits,
                    ),
                  ],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    (cryptoCalculatorController.isQtyAmountLoading.value ||
                            cryptoCalculatorController
                                .isPriceAmountLoading
                                .value)
                        ? SizedBox(
                            height: 32,
                            child: SpinKitThreeBounce(
                              size: 13,
                              color: theme.colorScheme.primary,
                            ),
                          )
                        : Icon(
                            size: 32,
                            Iconsax.arrange_circle_linear,
                            color: theme.colorScheme.outline,
                          ),
                  ],
                ),
              ),
              Text(
                cryptoCalculatorController.calculatorOrderType.value ==
                        OrderType.buyFromIranicard
                    ? 'payment_amount'.tr
                    : 'received_amount'.tr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => CustomTextField(
                  controller: cryptoCalculatorController.rialController,
                  decoration: InputDecoration(
                    hintText: 'amount_to_toman'.tr,
                    hintTextDirection: TextDirection.ltr,
                    hintStyle: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.outlineVariant,
                      fontWeight: FontWeight.w400,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: kIsWeb ? 20.5 : 16.5,
                      horizontal: 16,
                    ),
                    counterText: '',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: globalBorderRadius * 2,
                      borderSide: BorderSide(
                        width: 1.0,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    prefixIcon: FractionallySizedBox(
                      widthFactor: 0.5,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 12),
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer,
                                    borderRadius: globalBorderRadius * 25,
                                  ),
                                  child: Padding(
                                    padding: globalMarginAll,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'toman'.tr,
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSecondaryContainer,
                                                  fontSize: 8,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'toman'.tr,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 55,
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ],
                      ),
                    ),
                    prefixIconColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  textDirection: TextDirection.ltr,
                  onChanged: (value) {
                    setState(() {
                      cryptoCalculatorController.setRialControllerText(
                        value,
                        isFromCalculator: true,
                      );
                    });
                  },
                  parentContext: context,
                  enabled:
                      !cryptoCalculatorController.isPriceAmountLoading.value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      //only english digit and decimal point: RegExp(r'^(\d+)?\.?\d{0,8}'),
                      //persian and english number and comma
                      RegExp(r'^([۰-۹\d]+,)?[۰-۹\d]*(?:,[۰-۹\d]+)*'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (cryptoCalculatorController.calculatorCrypto != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        TextsController().convertDigitsByLocale(
                          '1 ${cryptoCalculatorController.calculatorCrypto!.nameFa}',
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${TextsController().convertDigitsByLocale(oneUnitCurrencyPrice.toToman(maxDigits: 0)).seRagham()} ${'toman'.tr}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 30),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          cryptoCalculatorController.isQtyAmountLoading.value ||
                              cryptoCalculatorController
                                  .isPriceAmountLoading
                                  .value
                          ? null
                          : () => _navigateToTradeScreen(),
                      style: buttonStyle,
                      child: cryptoCalculatorController.calculatorCrypto == null
                          ? MiniCustomErrorWidget(
                              textColor: theme.colorScheme.onPrimary,
                              onRetry: () {
                                widget.actionOnCloseModal!(
                                  cryptoCalculatorController.calculatorCrypto !=
                                          null
                                      ? cryptoCalculatorController
                                            .calculatorCrypto!
                                            .symbol
                                      : tradeController.defaultCrypto,
                                );
                              },
                            )
                          : Text(
                              cryptoCalculatorController
                                          .calculatorOrderType
                                          .value ==
                                      OrderType.buyFromIranicard
                                  ? 'buy'.tr
                                  : 'sell'.tr,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
