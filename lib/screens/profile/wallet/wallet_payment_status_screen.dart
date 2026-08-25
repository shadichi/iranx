// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/routes/app_navigator.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/purchase/payment_status_factor.dart';
import '/../models/route/routes_name.dart';
import '/../models/wallet/wallet_details.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/status_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/dotted_border.dart';
import '/../widgets/shimmer/button_shimmer.dart';
import '/../widgets/shimmer/charge_wallet_payment_status_screen_shimmer.dart';

class WalletPaymentStatusScreen extends StatefulWidget {
  final String factorId;
  final String? targetDestination;

  const WalletPaymentStatusScreen({
    super.key,
    required this.factorId,
    this.targetDestination,
  });

  @override
  State<WalletPaymentStatusScreen> createState() =>
      _WalletPaymentStatusScreenState();
}

class _WalletPaymentStatusScreenState extends State<WalletPaymentStatusScreen> {
  bool isLoading = false;

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  bool hasFailed = false;
  bool isSuccess = false;
  bool isWaiting = false;

  WalletChargePaymentStatus? payment;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await fetchPaymentStatus();
    });
    super.initState();
  }

  Future<void> fetchPaymentStatus() async {
    setState(() {
      isLoading = true;
      hasFailed = false;
    });

    await walletController.getWalletChargePaymentStatus(widget.factorId).then((
      value,
    ) async {
      if (value != null) {
        payment = value;

        isSuccess = payment!.status.status == StatusFlags.charge_wallet_success;
        isWaiting = payment!.status.status == StatusFlags.charge_wallet_waiting;
      } else {
        setState(() {
          hasFailed = true;
        });
      }
    });

    setState(() {
      isLoading = false;
    });
  }

  void _navigateToWalletScreen() {
    //navigate to rial wallet details transactions
    WalletDetails? rialWalletDetails = walletController.walletDetails
        .firstWhereOrNull(
          (element) => element.symbol == WalletController.rialSymbol,
        );
    if (rialWalletDetails != null) {
      AppNavigator.goNamed(
        routeName: RoutesName.walletTransactionScreen,
        extra: {"isComeFromPaymentStatus": true},
        queryParameters: {'symbol': rialWalletDetails.symbol},
      );
    } else {
      AppNavigator.goNamed(routeName: RoutesName.walletScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomScaffold(
      appBarBackButtonTap: () => AppNavigator.pop(),
      isContentLoading: isLoading,
      bottomSheetLoadingBuilder: (context) => const ButtonShimmer(),
      loadingBuilder: (context) =>
          const ChargeWalletPaymentStatusScreenShimmer(),
      bottomSheet: FilledButton(
        onPressed: () => _navigateToWalletScreen(),
        style: buttonStyle,
        child: Text('return_to_wallet'.tr),
      ),
      isContentFailed: hasFailed,
      errorBuilder: (context) =>
          CustomErrorWidget(onRetry: () async => await fetchPaymentStatus()),
      bodyBuilder: (context) => Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    Get.find<AssetsController>(
                      tag: AllControllersKey.assetsControllerKey,
                    ).getAsset(
                      isSuccess
                          ? Assets.of(
                              context,
                            ).images.svgs.wallet_charge_success_svg
                          : isWaiting
                          ? Assets.of(
                              context,
                            ).images.svgs.wallet_charge_waiting_svg
                          : Assets.of(
                              context,
                            ).images.svgs.wallet_charge_fail_svg,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isSuccess
                        ? 'wallet_charge_success'.tr
                        : isWaiting
                        ? 'please_wait'.tr
                        : 'wallet_charge_fail'.tr,
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: isSuccess || isWaiting
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.error,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSuccess
                        ? 'wallet_charge_success_desc'.tr
                        : isWaiting
                        ? 'wallet_charge_waiting_desc'.tr
                        : 'wallet_charge_fail_desc'.tr,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 24),
                  IntrinsicWidth(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius,
                        color: theme.colorScheme.onInverseSurface,
                      ),
                      child: DottedBorder(
                        borderRadius: globalBorderRadius,
                        color: theme.colorScheme.secondary,
                        strokeWidth: 1.0,
                        gap: 5.0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 20),
                            Text(
                              'wallet_charge_display_id'.tr,
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              TextsController().convertDigitsByLocale(
                                payment?.displayId.toString() ?? "",
                              ),
                              style: theme.textTheme.titleSmall!.copyWith(
                                color: theme.colorScheme.onSurface,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
