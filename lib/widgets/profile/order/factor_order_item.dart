// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/enum/purchase_type.dart';
import '/../controllers/purchase_selector_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/order/factor_order.dart';
import '/../models/route/routes_name.dart';
import '/../res/common/button_style.dart';
import '/../res/key/all_controllers_key.dart';

class FactorOrderItem extends StatefulWidget {
  const FactorOrderItem({
    super.key,
    required this.factor,
    this.onTap,
    this.isManually = false,
    this.onPaymentFinished,
  });

  final FactorOrder factor;
  final VoidCallback? onTap;
  final bool isManually;
  final Function(bool)? onPaymentFinished;

  @override
  State<FactorOrderItem> createState() => _FactorOrderItemState();
}

class _FactorOrderItemState extends State<FactorOrderItem> {
  PurchaseSelectorController purchaseSelectorController = Get.put(
    PurchaseSelectorController(),
    tag: AllControllersKey.purchaseControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline, width: 1),
        borderRadius: globalBorderRadius * 1.5,
      ),
      child: Column(
        children: [
          Padding(
            padding: globalMargin * 5,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      (widget.factor.method ?? '').tr,
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      "${TextsController().convertDigitsByLocale(widget.factor.paid.toStringAsFixed(0).toToman().seRagham())} ${"toman".tr}",
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.factor.gatewayName ??
                          (widget.factor.isManual ? 'manual_factor'.tr : ''),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline.withValues(alpha: 0.8),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '${'status'.tr} :',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.8,
                            ),
                          ),
                        ),
                        Text(
                          widget.factor.status.status.name.tr,
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          if (widget.onTap != null)
            Column(
              children: [
                const SizedBox(height: 12),
                const Divider(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  width: width,
                  child: FilledButton(
                    style: buttonStyle,
                    onPressed: !widget.isManually
                        ? widget.onTap
                        : () async {
                            AppNavigator.go(
                              route:
                                  "/${RoutesName.factorInvoiceScreen}"
                                  "/${widget.factor.id}/?type=${PurchaseType.receivedFactor.name}",
                              extra: {'source': AppNavigator.getCurrentUrl()},
                            );
                          },
                    child: Text(
                      widget.isManually ? 'pay'.tr : 'deposit_to_account'.tr,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
