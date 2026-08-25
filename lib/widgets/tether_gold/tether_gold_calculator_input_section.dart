// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/tether_gold/gold_crypto_calculator_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/snack_bars.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/order_type.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/textfield/custom_text_field.dart';

class TetherGoldCalculatorInputSection extends StatefulWidget {
  const TetherGoldCalculatorInputSection({super.key});

  @override
  State<TetherGoldCalculatorInputSection> createState() =>
      _TetherGoldCalculatorInputSectionState();
}

class _TetherGoldCalculatorInputSectionState
    extends State<TetherGoldCalculatorInputSection> {
  GoldCryptoCalculatorController goldCryptoCalculatorController = Get.find(
    tag: AllControllersKey.goldCryptoCalculatorControllerKey,
  );

  int allowedDecimalDigits = 5;

  void _navigateToTradeScreen() {
    final isRialValueEmpty = goldCryptoCalculatorController.rialController.text
        .trim()
        .isEmpty;
    final isQtyValueEmpty = goldCryptoCalculatorController
        .calculatorQtyController
        .text
        .trim()
        .isEmpty;

    // handle error cases
    if (isQtyValueEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_enter_currency_amount'.trParams({
          'currency': 'tether_gold'.tr,
        }),
        type: SnackBarType.fail,
      );
    } else if (isRialValueEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_enter_desired_toman_amount'.tr,
        type: SnackBarType.fail,
      );
    } else if (goldCryptoCalculatorController.selectedCrypto == null) {
      showSnackBar(
        title: 'error'.tr,
        message: 'error_occurred'.tr,
        type: SnackBarType.fail,
      );
    } else {
      //Set controller value
      goldCryptoCalculatorController.fillValueFromCalculator();

      //Navigate to trade screen
      AppNavigator.go(
        route:
            '/${RoutesName.tradeScreen}/${goldCryptoCalculatorController.selectedCrypto!.symbol}',
        extra: {
          'source': AppNavigator.getCurrentUrl(),
          'isComeFromCalculator': 'true',
        },
      );
    }
  }

  Widget get qtyTextField {
    ThemeData theme = Theme.of(context);

    return CustomTextField(
      onFocusChange: (bool hasFocus) {
        //set allowed decimal digits when focus on field
        if (hasFocus) {
          setState(() {
            allowedDecimalDigits = 3;
          });
        }
      },
      controller: goldCryptoCalculatorController.calculatorQtyController,
      parentContext: context,
      decoration: InputDecoration(
        hintText: 'amount_to_gram'.tr,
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
                    CustomCachedNetworkImage(
                      width: 24,
                      imageUrl:
                          goldCryptoCalculatorController
                              .selectedCrypto
                              ?.imageUrl ??
                          '',
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '18_karat_gold'.tr,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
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
        prefixIconColor: theme.colorScheme.onSurfaceVariant,
      ),
      textDirection: TextDirection.ltr,
      onChanged: (value) {
        goldCryptoCalculatorController.setGoldQtyControllerText(value);
      },
      inputFormatters: [CustomInputFormatter(allowedDecimalDigits)],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
  }

  Widget get tomanTextField {
    ThemeData theme = Theme.of(context);

    return CustomTextField(
      onFocusChange: (bool hasFocus) {
        //set allowed decimal digits when focus on field
        if (hasFocus) {
          setState(() {
            allowedDecimalDigits = 5;
          });
        }
      },
      controller: goldCryptoCalculatorController.rialController,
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                'toman'.tr,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontSize: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'toman'.tr,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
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
        prefixIconColor: theme.colorScheme.onSurfaceVariant,
      ),
      textDirection: TextDirection.ltr,
      onChanged: (value) {
        goldCryptoCalculatorController.setGoldRialControllerText(value);
      },
      parentContext: context,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          //only english digit and decimal point: RegExp(r'^(\d+)?\.?\d{0,8}'),
          //persian and english number and comma
          RegExp(r'^([۰-۹\d]+,)?[۰-۹\d]*(?:,[۰-۹\d]+)*'),
        ),
      ],
    );
  }

  Widget get oneQtyPrice {
    ThemeData theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            'price_of_1_gram_of_18_karat_gold'.tr,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.start,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  goldCryptoCalculatorController.defaultCrypto,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Flexible(
                child: Text(
                  ' ${TextsController().convertDigitsByLocale(goldCryptoCalculatorController.oneGramPerXAUT.toString())} ',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget relatedButtonWidget() {
    ThemeData theme = Theme.of(context);

    if (goldCryptoCalculatorController.selectedCrypto == null) {
      return MiniCustomErrorWidget(
        textColor: theme.colorScheme.onPrimary,
        onRetry: () {},
      );
    }

    return Obx(
      () => Text(
        goldCryptoCalculatorController.cryptoOrderType.value ==
                OrderType.buyFromIranicard
            ? 'buy'.tr
            : 'sell'.tr,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    //default coin is XAUT
    return Padding(
      padding: globalMargin * 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Obx(
            () => Text(
              goldCryptoCalculatorController.cryptoOrderType.value ==
                      OrderType.buyFromIranicard
                  ? 'buy'.tr
                  : 'sell'.tr,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          qtyTextField,
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                size: 32,
                Iconsax.arrange_circle_linear,
                color: theme.colorScheme.outline,
              ),
            ],
          ),
          Obx(
            () => Text(
              goldCryptoCalculatorController.cryptoOrderType.value ==
                      OrderType.buyFromIranicard
                  ? 'payment_amount'.tr
                  : 'received_amount'.tr,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 8),
          tomanTextField,
          const SizedBox(height: 16),
          oneQtyPrice,
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _navigateToTradeScreen,
                  style: buttonStyle,
                  child: relatedButtonWidget(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
