// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../res/enum/order_type.dart';
import '../../res/enum/selected_buy_type.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/row_column_item_section.dart';

class CryptoPriceDetailModal extends StatefulWidget {
  const CryptoPriceDetailModal({super.key});

  @override
  State<CryptoPriceDetailModal> createState() => _CryptoPriceDetailModalState();
}

class _CryptoPriceDetailModalState extends State<CryptoPriceDetailModal> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 8,
      child: ListView(
        shrinkWrap: true,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'final_price'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Obx(
                () => Expanded(
                  child: RichText(
                    textAlign: TextAlign.end,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoCalculatorController.cryptoFinalPrice.value)).seRagham()} ',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: 'toman'.tr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(thickness: 0.5, color: theme.colorScheme.outlineVariant),
          //show wage of the selected gateway if buy from iranicard and selected buy type was directBuy
          if (cryptoCalculatorController.selectedBuyType ==
                  SelectedBuyType.directBuy &&
              cryptoCalculatorController.cryptoOrderType.value ==
                  OrderType.buyFromIranicard) ...[
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'blockchain_network_transfer_fee'.tr,
              needDivider: false,
              value: Text(
                '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoCalculatorController.selectedNetwork.value?.withdrawFee ?? '0'))} ${cryptoCalculatorController.crypto?.nameFa}',
                style: theme.textTheme.titleSmall,
                maxLines: 2,
              ),
            ),
          ],
          const SizedBox(height: 16),
          RowColumnItemSection(
            title: 'wage'.tr,
            needDivider: false,
            value: Text(
              '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoCalculatorController.priceMakerWage.toToman().seRagham()))} ${'toman'.tr}',
              style: theme.textTheme.titleSmall,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
