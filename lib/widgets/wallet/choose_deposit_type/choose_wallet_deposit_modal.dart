// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/routes/app_navigator.dart';
import '../../common/custom_status_section.dart';
import '../../modal_item_selection.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/status.dart';
import '/../res/assets.dart';
import '/../res/enum/status_types.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import 'choose_rial_wallet_charge_method.dart';

class ChooseWalletDepositModal extends StatefulWidget {
  const ChooseWalletDepositModal({super.key});

  @override
  State<ChooseWalletDepositModal> createState() =>
      _ChooseWalletDepositModalState();
}

class _ChooseWalletDepositModalState extends State<ChooseWalletDepositModal> {
  var _isMenuExpanded = false;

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
            'choose_your_deposit_type'.tr,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ExpansionTile(
          title: ModalItemSelection(
            needDivider: false,
            needTrailingIcon: false,
            itemTitle: 'toman_deposit'.tr,
            itemTitleColor: _isMenuExpanded
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
            svgPicture: assetsController.getAsset(
              Assets.of(context).images.svgs.deposit_money_svg,
            ),
          ),
          onExpansionChanged: (value) {
            setState(() {
              _isMenuExpanded = value;
            });
          },
          iconColor: theme.colorScheme.outline,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isMenuExpanded
                    ? Iconsax.arrow_up_2_linear
                    : Iconsax.arrow_down_1_linear,
                color: _isMenuExpanded
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
                size: 24,
              ),
              const SizedBox(width: 22),
            ],
          ),
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          dense: true,
          visualDensity: VisualDensity.compact,
          children: const [ChooseRialWalletChargeMethod()],
        ),
        if (_isMenuExpanded) const SizedBox(height: 8),
        Divider(
          height: 0,
          thickness: 1,
          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
        ),
        ModalItemSelection(
          onTap: () {
            // Close modal
            AppNavigator.pop();

            // Navigate to deposit screen
            AppNavigator.goNamed(
              routeName: RoutesName.cryptoDepositScreen,
              extra: {"source": AppNavigator.getCurrentUrl()},
            );
          },
          isDeactivate: !walletController.hasCryptoWallet,
          needDivider: false,
          needTrailingIcon: false,
          svgPicture: assetsController.getAsset(
            Assets.of(context).images.svgs.deposit_bitcoin_convert_svg,
          ),
          itemTitle: 'cryptocurrency_deposit'.tr,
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
