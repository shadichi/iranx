// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/crypto/discount_crypto_controller.dart';
import '../../controllers/purchase/invoice_purchase_controller.dart';
import '../../controllers/utils/size_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../controllers/utils/timer_controller.dart';
import '../../res/common/button_style.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/row_column_item_section.dart';

class InvoicePriceSection extends StatelessWidget {
  final VoidCallback onClick;
  final bool isLoading;
  final bool isDiscountCrypto;

  InvoicePriceSection({
    super.key,
    required this.onClick,
    required this.isLoading,
    this.isDiscountCrypto = false,
  });

  final InvoicePurchaseController invoicePurchaseController = Get.find(
    tag: AllControllersKey.invoicePurchaseControllerKey,
  );

  num calculateDiscountCryptoPrice() {
    DiscountCryptoController discountCryptoController = Get.find(
      tag: AllControllersKey.discountCryptoControllerKey,
    );

    num priceBeforeDiscount =
        (invoicePurchaseController.factor?.totalPrice ?? 0) /
        ((100 - discountCryptoController.discountPercent) / 100);

    return priceBeforeDiscount -
        (invoicePurchaseController.factor?.totalPrice ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Obx(
      () => Column(
        children: [
          if (invoicePurchaseController.discountPrice.value > 0 &&
              invoicePurchaseController.isDiscountCodeApplied.value) ...[
            RowColumnItemSection(
              needDivider: false,
              title: 'discount'.tr,
              value: RichText(
                textAlign: TextAlign.end,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          '${TextsController().convertDigitsByLocale(invoicePurchaseController.discountPrice.value.toToman()).seRagham()} ',
                      style: theme.textTheme.titleSmall,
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
            const SizedBox(height: 8),
          ],

          if (isDiscountCrypto) ...[
            RowColumnItemSection(
              needDivider: false,
              title: 'discount'.tr,
              value: RichText(
                textAlign: TextAlign.end,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          '(${TextsController().convertDigitsByLocale(Get.find<DiscountCryptoController>(tag: AllControllersKey.discountCryptoControllerKey).discountPercent.toString())}%) ',
                      style: theme.textTheme.bodySmall,
                    ),
                    TextSpan(
                      text:
                          '${TextsController().convertDigitsByLocale(calculateDiscountCryptoPrice().toToman().seRagham())} ',
                      style: theme.textTheme.titleSmall,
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
            const SizedBox(height: 8),
          ],

          if (invoicePurchaseController.bankPayableAmount.value > 0) ...[
            RowColumnItemSection(
              needDivider: false,
              title: 'bank_payable_amount'.tr,
              value: RichText(
                textAlign: TextAlign.end,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          '${TextsController().convertDigitsByLocale(invoicePurchaseController.bankPayableAmount.value.toToman()).seRagham()} ',
                      style: theme.textTheme.titleSmall,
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
            const SizedBox(height: 8),
          ],
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: balanceSection(context),
          ),
          SizedBox(
            width: width,
            child: Obx(
              () => FilledButton(
                onPressed:
                    invoicePurchaseController.isRefetchingFactor.value ||
                        invoicePurchaseController.isDiscountLoading.value ||
                        isLoading
                    ? null
                    : onClick,
                style: buttonStyle,
                child: Text(
                  textDirection:
                      invoicePurchaseController.isRefetchingFactor.value
                      ? .rtl
                      : .ltr,
                  invoicePurchaseController.isRefetchingFactor.value
                      ? 'updating_price'.tr
                      : '( ${TextsController().convertDigitsByLocale(TimerController().minutesDisplayString(invoicePurchaseController.counter.value))} : ${TextsController().convertDigitsByLocale(TimerController().secondsDisplayString(invoicePurchaseController.counter.value))} )  ${'pay'.tr}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget balanceSection(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Obx(
      () => invoicePurchaseController.useWalletBalance.value
          ? Column(
              children: [
                RowColumnItemSection(
                  needDivider: false,
                  title: 'wallet_payable_amount'.tr,
                  value: RichText(
                    textAlign: .end,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${TextsController().convertDigitsByLocale(invoicePurchaseController.walletPayableAmount.value.toToman()).seRagham()} ',
                          style: theme.textTheme.titleSmall,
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
                const SizedBox(height: 8),
              ],
            )
          : const SizedBox.shrink(),
    );
  }
}
