// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../common/custom_error_widget.dart';
import '../../common/snack_bars.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/enum/charge_wallet_type.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/shimmer/rial_charge_payment_method_shimmer.dart';
import 'deposit_menu_item.dart';

class ChooseRialWalletChargeMethod extends StatefulWidget {
  final bool needTitle;

  const ChooseRialWalletChargeMethod({super.key, this.needTitle = false});

  @override
  State<ChooseRialWalletChargeMethod> createState() =>
      _ChooseRialWalletChargeMethodState();
}

class _ChooseRialWalletChargeMethodState
    extends State<ChooseRialWalletChargeMethod> {
  Map<ChargeWalletType, void Function()> navigateToDestinationRoute = {};

  bool isFailed = false;
  bool isLoading = false;

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  Future<void> _fetchPaymentMethods() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    bool isSuccess = await walletController.getPaymentMethods();
    if (!isSuccess) {
      setState(() {
        isFailed = true;
      });

      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: walletController.apiMessage,
      );
    } else {
      //set the destination route
      navigateToDestinationRoute = {
        ChargeWalletType.online: navigateToOnlineCharge,
        ChargeWalletType.with_payment_id: navigateToWithIdCharge,
        ChargeWalletType.without_payment_id: navigateToWithoutIdCharge,
      };
    }

    setState(() {
      isLoading = false;
    });
  }

  void navigateToOnlineCharge() {
    //close modal bottom sheet
    AppNavigator.pop();

    AppNavigator.goNamed(
      routeName: RoutesName.walletChargeScreen,
      extra: {'targetUrlAfterPayment': AppNavigator.getCurrentUrl()},
    );
  }

  void navigateToWithoutIdCharge() {
    //close modal bottom sheet
    AppNavigator.pop();

    AppNavigator.goNamed(
      routeName: RoutesName.depositCharge,
      queryParameters: {'type': ChargeWalletType.without_payment_id.name},
    );
  }

  void navigateToWithIdCharge() {
    //close modal bottom sheet
    AppNavigator.pop();

    AppNavigator.goNamed(
      routeName: RoutesName.depositCharge,
      queryParameters: {'type': ChargeWalletType.with_payment_id.name},
    );
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async => await _fetchPaymentMethods(),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      children: [
        if (widget.needTitle) ...[
          const SizedBox(height: 18),
          Padding(
            padding: globalMargin * 4,
            child: Text(
              'choose_your_deposit_type'.tr,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        if (isLoading) ...[
          const RialChargePaymentMethodShimmer(),
        ] else if (isFailed) ...[
          CustomErrorWidget(
            ignoreHeightParameter: false,
            onRetry: () async => _fetchPaymentMethods(),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: walletController.paymentMethods.length,
            itemBuilder: (BuildContext context, int index) {
              return DepositMenuItem(
                onTap: () {
                  //navigate to target destination
                  navigateToDestinationRoute[walletController
                          .paymentMethods[index]
                          .slug]
                      ?.call();
                },
                title: walletController.paymentMethods[index].label,
                subTitle: 'up_to_price_by_toman'.trParams({
                  'price': walletController.paymentMethods[index].maximumAmount
                      .toToman(maxDigits: 0)
                      .seRagham(),
                }),
                description: walletController.paymentMethods[index].description,
              );
            },
          ),
        ],
      ],
    );
  }
}
