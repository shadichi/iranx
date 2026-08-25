// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/enum/purchase_type.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/received_factor.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/button_style.dart';
import '/../res/crypto_module.dart';
import '/../res/enum/status_types.dart';
import '/../res/iconsax.dart';
import '/../widgets/common/custom_status_section.dart';

class ReceivedFactorItem extends StatelessWidget {
  final ReceivedFactor receivedFactor;
  final VoidCallback onTap;

  const ReceivedFactorItem({
    super.key,
    required this.receivedFactor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return InkWell(
      onTap: receivedFactor.status.status != StatusFlags.waiting_to_pay
          ? onTap
          : null,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: globalMarginAll * 4,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 2,
              color: theme.colorScheme.surfaceContainerLowest,
            ),
            width: width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TextsController().convertDigitsByLocale(
                              '#${receivedFactor.displayId}',
                            ),
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${receivedFactor.expireDate.toLocal().toPersianDateStr()} | ${TextsController().convertDigitsByLocale(TextsController().correctDateTimeType(receivedFactor.expireDate.toLocal().minute))} : ${TextsController().convertDigitsByLocale(TextsController().correctDateTimeType(receivedFactor.expireDate.toLocal().hour))}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            CryptoModule.crypto.name,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    CustomStatusSection(status: receivedFactor.status),
                  ],
                ),
                const SizedBox(height: 15),
                Divider(
                  color: theme.colorScheme.secondaryContainer,
                  thickness: 1,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Iconsax.card_tick_linear,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${'total_amount'.tr} : ${TextsController().convertDigitsByLocale(receivedFactor.total.toToman().toString().seRagham())}  ${'toman'.tr}',
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (receivedFactor.status.status ==
                        StatusFlags.waiting_to_pay) ...[
                      FilledButton(
                        onPressed: () {
                          AppNavigator.go(
                            route:
                                "/${RoutesName.factorInvoiceScreen}"
                                "/${receivedFactor.id}/?type=${PurchaseType.receivedFactor.name}",
                            extra: {'source': AppNavigator.getCurrentUrl()},
                          );
                        },
                        style: buttonStyle,
                        child: Text('pay_received_factor'.tr),
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Text(
                            'invoice_details'.tr,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
