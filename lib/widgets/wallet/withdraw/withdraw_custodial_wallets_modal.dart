// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/routes/app_navigator.dart';
import '/../controllers/profile/wallet/withdraw_deposit_controller.dart';
import '/../global_configs.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../res/assets.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/textfield/custom_text_field.dart';
import 'withdraw_custodial_wallet_item.dart';

class WithdrawCustodialWalletsModal extends StatefulWidget {
  const WithdrawCustodialWalletsModal({super.key});

  @override
  State<WithdrawCustodialWalletsModal> createState() =>
      _WithdrawCustodialWalletsModalState();
}

class _WithdrawCustodialWalletsModalState
    extends State<WithdrawCustodialWalletsModal> {
  List<ActiveCustodialWallet> filteredList = [];

  WithdrawDepositController withdrawDepositController = Get.find(
    tag: AllControllersKey.withDrawDepositControllerKey,
  );

  TextEditingController searchTextEditingController = TextEditingController();

  @override
  void initState() {
    filteredList = withdrawDepositController.activeCustodialWallets;
    super.initState();
  }

  //filter list base on farsi/english name and symbol
  //this filter is internal and didn't use api
  void filterList(String searchText) {
    setState(() {
      filteredList = withdrawDepositController.activeCustodialWallets.where((
        item,
      ) {
        bool nameEng = item.name.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        bool faName = item.faName.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        bool symbol = item.symbol.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        faName = item.faName.toLowerCase().contains(searchText.toLowerCase());
        return nameEng || faName || symbol;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: globalMargin * 4,
          child: CustomTextField(
            controller: searchTextEditingController,
            labelText: 'search_in_wallets'.tr,
            parentContext: context,
            onChanged: (value) => filterList(value),
            prefixIcon: Icon(
              size: 24,
              Iconsax.search_normal_linear,
              color: theme.colorScheme.outline,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  FocusScope.of(context).unfocus();
                  searchTextEditingController.text = '';
                  filteredList =
                      withdrawDepositController.activeCustodialWallets;
                });
              },
              icon: searchTextEditingController.text.trim().isNotEmpty
                  ? Icon(
                      size: 18,
                      Icons.close_rounded,
                      color: theme.colorScheme.outline,
                    )
                  : const SizedBox(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (filteredList.isEmpty) ...[
          Center(
            child: Column(
              children: [
                const SizedBox(height: 50),
                SvgPicture.asset(
                  Get.find<AssetsController>(
                    tag: AllControllersKey.assetsControllerKey,
                  ).getAsset(
                    Assets.of(
                      context,
                    ).images.svgs.no_custodial_wallet_found_svg,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'no_wallet_with_this_name_found'.tr,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ] else ...[
          ListView.builder(
            shrinkWrap: true,
            itemCount: filteredList.length,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: () {
                  AppNavigator.pop(
                    result:
                        '${filteredList[index].faName} / ${filteredList[index].symbol}',
                  );
                },
                child: WithdrawCustodialWalletItem(
                  activeCustodialWallet: filteredList[index],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
