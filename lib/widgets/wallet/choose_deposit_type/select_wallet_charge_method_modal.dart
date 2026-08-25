// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../common/custom_error_widget.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/enum/charge_wallet_type.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/shimmer/wallet_charge_payment_method_shimmer.dart';
import 'select_wallet_charge_method_item.dart';

class SelectWalletChargeMethodModal extends StatefulWidget {
  final String? balance;

  const SelectWalletChargeMethodModal({super.key, this.balance});

  @override
  State<SelectWalletChargeMethodModal> createState() =>
      _SelectWalletChargeMethodModalState();
}

class _SelectWalletChargeMethodModalState
    extends State<SelectWalletChargeMethodModal> {
  bool isFailed = false;
  bool isLoading = false;

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  Map<ChargeWalletType, (void Function(), IconData)>
  navigationDestinationRouteAndIcon = {};

  Future<void> _fetchPaymentMethods() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    final bool isSuccess = await walletController.getPaymentMethods();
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
      //set the destination route icon

      navigationDestinationRouteAndIcon = {
        ChargeWalletType.online: (
          navigateToOnlineCharge,
          Iconsax.card_pos_linear,
        ),
        ChargeWalletType.with_payment_id: (
          navigateToWithIdCharge,
          Iconsax.check_linear,
        ),
        ChargeWalletType.without_payment_id: (
          navigateToWithoutIdCharge,
          Iconsax.bank_linear,
        ),
      };
    }

    setState(() {
      isLoading = false;
    });
  }

  void navigateToOnlineCharge() {
    //close the modal
    AppNavigator.pop();
    //go to charge wallet screen
    AppNavigator.goNamed(
      routeName: RoutesName.walletChargeScreen,
      extra: {
        'source': AppNavigator.getCurrentUrl(),
        'balance': widget.balance,
        'targetUrlAfterPayment': AppNavigator.getCurrentUrl(),
      },
    );
  }

  void navigateToWithoutIdCharge() {
    AppNavigator.pop();
    AppNavigator.goNamed(
      routeName: RoutesName.depositCharge,
      queryParameters: {"type": ChargeWalletType.without_payment_id.name},
      extra: {
        'source': AppNavigator.getCurrentUrl(),
        'balance': widget.balance,
      },
    );
  }

  void navigateToWithIdCharge() {
    //close modal bottom sheet
    AppNavigator.pop();

    AppNavigator.goNamed(
      routeName: RoutesName.depositCharge,
      queryParameters: {"type": ChargeWalletType.with_payment_id.name},
      extra: {
        'source': AppNavigator.getCurrentUrl(),
        'balance': widget.balance,
      },
    );
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchPaymentMethods();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return ListView(
      shrinkWrap: true,
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: globalMargin * 4,
          child: Text(
            'choose_your_deposit_type'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        if (isLoading) ...[
          const SizedBox(height: 22),
          const WalletChargePaymentMethodShimmer(),
        ] else if (isFailed) ...[
          CustomErrorWidget(
            ignoreHeightParameter: false,
            onRetry: () async => _fetchPaymentMethods(),
          ),
        ] else ...[
          const SizedBox(height: 16),
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: walletController.paymentMethods.length,
            shrinkWrap: true,
            itemBuilder: (BuildContext context, int index) {
              return SelectWalletChargeMethodItem(
                onTap: () {
                  navigationDestinationRouteAndIcon[walletController
                          .paymentMethods[index]
                          .slug]
                      ?.$1
                      .call();
                },
                icon:
                    navigationDestinationRouteAndIcon[walletController
                            .paymentMethods[index]
                            .slug]
                        ?.$2 ??
                    Iconsax.card_pos_linear,
                itemTitle: walletController.paymentMethods[index].label.tr,
                itemSubTitle: TextsController().convertDigitsByLocale(
                  'up_to_price_by_toman'.trParams({
                    'price': walletController
                        .paymentMethods[index]
                        .maximumAmount
                        .toToman()
                        .seRagham(),
                  }),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
