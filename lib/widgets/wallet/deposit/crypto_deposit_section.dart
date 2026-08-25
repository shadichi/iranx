// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../models/route/routes_name.dart';
import '../../support/full_screen_image_slider_screen.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class CryptoDepositSection extends StatefulWidget {
  final String symbol;
  final ActiveCustodialWallet activeCustodialWallet;

  const CryptoDepositSection({
    super.key,
    required this.symbol,
    required this.activeCustodialWallet,
  });

  @override
  State<CryptoDepositSection> createState() => _CryptoDepositSectionState();
}

class _CryptoDepositSectionState extends State<CryptoDepositSection> {
  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: InkWell(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            onTap: () => AppNavigator.push(
              id: RoutesName.fullImageSliderScreen,
              page: FullScreenImageSliderScreen(
                imageUrls: [
                  (withdrawDepositController.cryptoWalletAddress ?? "", true),
                ],
                currentActiveIndex: 0,
              ),
              withTransition: true,
            ),
            child: Container(
              decoration: BoxDecoration(borderRadius: globalBorderRadius),
              child: QrImageView(
                data: withdrawDepositController.cryptoWalletAddress ?? "",
                version: QrVersions.auto,
                size: 150,
                gapless: true,
                dataModuleStyle: QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: theme.colorScheme.onSurface,
                ),
                eyeStyle: QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            "${"deposit_address".tr} ${widget.symbol}",
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "${"deposit_address".tr} ${widget.symbol}",
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () {
            TextsController().copyTextToClipboard(
              withdrawDepositController.cryptoWalletAddress ?? "",
              context: context,
            );
          },
          child: Container(
            width: width,
            padding: verticalGlobalMargin * 4,
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: globalBorderRadius,
            ),
            child: Row(
              children: [
                const SizedBox(width: 25),
                Expanded(
                  child: Text(
                    withdrawDepositController.cryptoWalletAddress ?? "",
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.left,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Iconsax.copy_linear, color: theme.colorScheme.outline),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        if (withdrawDepositController.cryptoMemoTag != null &&
            withdrawDepositController.cryptoMemoTag!.isNotEmpty) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'tag_or_memo_in_network'.trParams({
                  'network':
                      withdrawDepositController
                          .selectedNetwork
                          .$2
                          .value
                          ?.name ??
                      "",
                }),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () {
                  TextsController().copyTextToClipboard(
                    withdrawDepositController.cryptoMemoTag ?? "",
                    context: context,
                  );
                },
                child: Container(
                  padding: verticalGlobalMargin * 4,
                  width: width,
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    borderRadius: globalBorderRadius,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 25),
                      Expanded(
                        child: Text(
                          withdrawDepositController.cryptoMemoTag ?? "",
                          style: theme.textTheme.labelLarge,
                          textAlign: TextAlign.left,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Iconsax.copy_linear,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'memo_tag_caution'.tr,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
