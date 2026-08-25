// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/utils/text_controller.dart';
import '../../../res/key/all_controllers_key.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';

class CryptoMinMaxSection extends StatefulWidget {
  final String? cryptoName;

  const CryptoMinMaxSection({super.key, this.cryptoName});

  @override
  State<CryptoMinMaxSection> createState() => _CryptoMinMaxSectionState();
}

class _CryptoMinMaxSectionState extends State<CryptoMinMaxSection> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return GetBuilder(
      init: cryptoCalculatorController,
      builder: (_) => Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.labelSmall,
                children: [
                  TextSpan(
                    text: 'amount_should_between'.tr,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  TextSpan(
                    text: widget.cryptoName != null
                        ? TextsController()
                              .convertDigitsByLocale(
                                TextsController().removeTrailingZeros(
                                  cryptoCalculatorController.minQty
                                      .toStringWithMaxPrecision(maxDigits: 4),
                                ),
                              )
                              .customSeRagham()
                        : TextsController()
                              .convertDigitsByLocale(
                                cryptoCalculatorController.minAmount.toToman(
                                  maxDigits: 0,
                                ),
                              )
                              .customSeRagham(),
                  ),
                  TextSpan(
                    text: ' ${'until'.tr} ',
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  TextSpan(
                    text: widget.cryptoName != null
                        ? '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoCalculatorController.maxQty.toStringWithMaxPrecision(maxDigits: 4))).customSeRagham()} ${widget.cryptoName}'
                        : '${TextsController().convertDigitsByLocale(cryptoCalculatorController.maxAmount.toToman(maxDigits: 0)).customSeRagham()} ${'toman'.tr}',
                  ),
                  TextSpan(
                    text: ' ${'be'.tr}.',
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
