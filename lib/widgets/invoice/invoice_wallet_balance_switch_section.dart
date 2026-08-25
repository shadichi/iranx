// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/profile/wallet/wallet_controller.dart';
import '../../controllers/purchase/invoice_purchase_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../models/wallet/wallet_details.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/mini_custom_error_widget.dart';
import '../common/spin_kit_three_bounce.dart';
import '../purchase/purchase_box_section.dart';

class InvoiceWalletBalanceSwitchSection extends StatefulWidget {
  const InvoiceWalletBalanceSwitchSection({super.key});

  @override
  State<InvoiceWalletBalanceSwitchSection> createState() =>
      _InvoiceWalletBalanceSwitchSectionState();
}

class _InvoiceWalletBalanceSwitchSectionState
    extends State<InvoiceWalletBalanceSwitchSection> {
  InvoicePurchaseController invoicePurchaseController = Get.find(
    tag: AllControllersKey.invoicePurchaseControllerKey,
  );

  bool isWalletLoading = true;
  bool isWalletFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchWalletsDetail();
    });
  }

  Function(bool)? onToggleUseWalletSwitch() =>
      invoicePurchaseController.shouldUseWalletBalance.value
      ? null
      : (bool value) =>
            invoicePurchaseController.switchWalletUsageActivation(value);

  /// Fetch wallet balance
  Future<void> _fetchWalletsDetail() async {
    setState(() {
      isWalletLoading = true;
      isWalletFailed = false;
    });

    await invoicePurchaseController.walletController.isWalletEnable();

    if (invoicePurchaseController.walletController.hasRialWallet) {
      await invoicePurchaseController.walletController.getWalletDetails();

      /// Calculate rial wallet total
      setState(() {
        invoicePurchaseController.totalWalletBalance =
            invoicePurchaseController.walletController.walletDetails
                .firstWhereOrNull(
                  (WalletDetails item) =>
                      item.symbol == WalletController.rialSymbol,
                )
                ?.price ??
            0;
      });

      invoicePurchaseController.switchWalletUsageActivation(false);
    } else {
      setState(() => isWalletFailed = true);
    }
    setState(() => isWalletLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return PurchaseBoxSection(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      borderRadius: globalBorderRadius * 2,
      children: [
        Padding(
          padding: globalMargin * 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'use_wallet_balance'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (isWalletLoading) ...[
                    SizedBox(
                      height: 30,
                      child: SpinKitThreeBounce(
                        size: 13,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ] else if (isWalletFailed) ...[
                    MiniCustomErrorWidget(
                      text: 'error'.tr,
                      height: 30,
                      onRetry: () async => await _fetchWalletsDetail(),
                    ),
                  ] else ...[
                    SizedBox(
                      height: 30,
                      child: Column(
                        children: [
                          const SizedBox(height: 2),
                          Text(
                            "${'balance'.tr}: ${TextsController().convertDigitsByLocale(invoicePurchaseController.totalWalletBalance.toToman()).seRagham()} ${'toman'.tr}",
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                ],
              ),
              Obx(
                () => Switch(
                  activeTrackColor: theme.colorScheme.primary,
                  value: invoicePurchaseController.useWalletBalance.value,
                  onChanged: onToggleUseWalletSwitch(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
