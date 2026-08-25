// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '../../../models/wallet/active_custodial_wallet.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';

class WithdrawFinalPrice extends StatefulWidget {
  final ActiveCustodialWallet selectedCustodialWallet;

  const WithdrawFinalPrice({super.key, required this.selectedCustodialWallet});

  @override
  State<WithdrawFinalPrice> createState() => _WithdrawFinalPriceState();
}

class _WithdrawFinalPriceState extends State<WithdrawFinalPrice> {
  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: globalMarginAll * 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: globalBorderRadius,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'withdrawal_rate'.tr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  Flexible(
                    child: Obx(
                      () => RichText(
                        textAlign: TextAlign.end,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${widget.selectedCustodialWallet.symbol}  ',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                            TextSpan(
                              text: TextsController()
                                  .convertDigitsByLocale(
                                    withdrawDepositController
                                                .enteredQtyAmount
                                                .value !=
                                            ''
                                        ? withdrawDepositController
                                              .enteredQtyAmount
                                              .value
                                        : '0',
                                  )
                                  .seRagham(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'withdrawal_network_fee'.tr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  Flexible(
                    child: Obx(
                      () => RichText(
                        textAlign: TextAlign.end,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: widget.selectedCustodialWallet.symbol,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                            TextSpan(
                              text:
                                  '  ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(withdrawDepositController.feeInQty.value))}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'received_amount'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Flexible(
                    child: Obx(
                      () => RichText(
                        textAlign: TextAlign.end,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(withdrawDepositController.receivedQtyAmount.value).seRagham())}  ',
                              style: theme.textTheme.titleMedium,
                            ),
                            TextSpan(
                              text: widget.selectedCustodialWallet.symbol,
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
            ],
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}
