// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/routes/app_navigator.dart';
import '../../modal_item_selection.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/status.dart';
import '/../res/assets.dart';
import '/../res/enum/status_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_status_section.dart';

class ChooseWalletWithdrawModal extends StatefulWidget {
  const ChooseWalletWithdrawModal({super.key});

  @override
  State<ChooseWalletWithdrawModal> createState() =>
      _ChooseWalletWithdrawModalState();
}

class _ChooseWalletWithdrawModalState extends State<ChooseWalletWithdrawModal> {
  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );
  AssetsController assetsController = Get.find(
    tag: AllControllersKey.assetsControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      children: [
        const SizedBox(height: 18),
        Padding(
          padding: globalMargin * 4,
          child: Text(
            'choose_your_withdraw_type'.tr,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ModalItemSelection(
          onTap: () {
            //close modal
            AppNavigator.pop();

            AppNavigator.goNamed(routeName: RoutesName.tomanWithdrawScreen);
          },
          itemTitle: 'toman_withdraw'.tr,
          needTrailingIcon: false,
          svgPicture: assetsController.getAsset(
            Assets.of(context).images.svgs.deposit_money_svg,
          ),
          extraWidget: Obx(
            () => Text(
              '${TextsController().convertDigitsByLocale(walletController.rialWalletBalance.value.toToman().seRagham())}  ${'toman'.tr}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        ModalItemSelection(
          onTap: () {
            //close modal
            AppNavigator.pop();

            AppNavigator.goNamed(
              routeName: RoutesName.cryptoWithdrawScreen,
              extra: {"source": AppNavigator.getCurrentUrl()},
            );
          },
          isDeactivate: !walletController.hasCryptoWallet,
          needDivider: false,
          needTrailingIcon: false,
          svgPicture: assetsController.getAsset(
            Assets.of(context).images.svgs.deposit_bitcoin_convert_svg,
          ),
          itemTitle: 'cryptocurrency_withdraw'.tr,
          extraWidget: !walletController.hasCryptoWallet
              ? const CustomStatusSection(
                  status: Status(
                    status: StatusFlags.deactivated,
                    type: StatusType.info,
                  ),
                )
              : null,
        ),
      ],
    );
  }
}
