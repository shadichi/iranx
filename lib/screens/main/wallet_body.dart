// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/wallet/wallet_controller.dart';
import '../../controllers/scroll_controller_manager.dart';
import '../../controllers/utils/text_controller.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/wallet_action_type.dart';
import '../../widgets/common/custom_login_section.dart';
import '../../widgets/common/custom_modal_bottom_sheet.dart';
import '../../widgets/common/snack_bars.dart';
import '../../widgets/wallet/choose_deposit_type/choose_wallet_deposit_modal.dart';
import '../../widgets/wallet/withdraw/choose_wallet_withdraw_modal.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../global_configs.dart';
import '/../models/wallet/wallet_details.dart';
import '/../res/common/button_style.dart';
import '/../res/common/color_scheme.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/collapsing_appbar/custom_collapsing_appbar.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/custom_check_box.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/wallet_list_item_shimmer.dart';
import '/../widgets/wallet/wallet_header_section.dart';
import '/../widgets/wallet/wallet_list_item.dart';

class WalletBody extends StatefulWidget {
  final WalletActionType? walletActionType;
  const WalletBody({super.key, this.walletActionType});

  @override
  State<WalletBody> createState() => _WalletBodyState();
}

class _WalletBodyState extends State<WalletBody> {
  bool showSmallAssets = false;

  List<WalletDetails> wallets = [];

  Worker? worker;

  bool isWalletLoading = false;
  bool isWalletFailed = false;
  int selectedButtonIndex = -1;

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  ScrollControllerManager scrollControllerManager = Get.find(
    tag: AllControllersKey.scrollControllerManagerKey,
  );

  Future<void> fetchWalletsDetails() async {
    setState(() {
      isWalletLoading = true;
      isWalletFailed = false;

      showSmallAssets = false;
    });
    await walletController.isWalletEnable();
    if (walletController.hasRialWallet || walletController.hasCryptoWallet) {
      await walletController.getWalletDetails().then((isSuccess) {
        if (!isSuccess) {
          setState(() {
            isWalletFailed = true;
          });
          showSnackBar(
            title: 'error'.tr,
            message: walletController.apiMessage,
            type: SnackBarType.fail,
          );
        } else {
          wallets = walletController.walletDetails;
        }
      });
    } else {
      setState(() {
        isWalletFailed = true;
      });
    }
    setState(() {
      isWalletLoading = false;
    });
  }

  //set selected button index for color button
  //-1 ~> nothing selected
  //0 ~> deposit
  //1 ~> withdraw
  void setSelectedIndex(int selected) {
    setState(() {
      selectedButtonIndex = selected;
    });
  }

  @override
  void initState() {
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (authController.isAuth) {
        await fetchWalletsDetails();
      }

      _handleUpComingWalletActionType();
    });
    worker = ever(authController.isLoggedIn, (isLoggedIn) async {
      if (isLoggedIn) await fetchWalletsDetails();
    });
    super.initState();
  }

  void _handleUpComingWalletActionType() {
    switch (widget.walletActionType) {
      case WalletActionType.deposit:
        _handleDepositClick();
        break;
      case WalletActionType.withdrawal:
        _handleWithdrawClick();
        break;
      default:
      //do nothing
    }
  }

  void _handleDepositClick() {
    setSelectedIndex(0);

    CustomModalBottomSheet(
      bottomSheetModal: const ChooseWalletDepositModal(),
      actionOnCloseModal: (value) {
        //back to default color
        setSelectedIndex(-1);
      },
    ).openBottomSheet(context: context);
  }

  void _handleWithdrawClick() {
    setSelectedIndex(1);

    CustomModalBottomSheet(
      bottomSheetModal: const ChooseWalletWithdrawModal(),
      actionOnCloseModal: (value) {
        //back to default color
        setSelectedIndex(-1);
      },
    ).openBottomSheet(context: context);
  }

  void _filterSmallAssets() {
    setState(() {
      showSmallAssets = !showSmallAssets;
      if (showSmallAssets) {
        //remove zero balance wallet form the list
        wallets = walletController.walletDetails.where((item) {
          return item.qty != '0' || item.price != 0;
        }).toList();
      } else {
        wallets = walletController.walletDetails;
      }
    });
  }

  @override
  void dispose() {
    worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return !authController.isAuth
        ? CustomLoginSection(text: 'please_login_to_view_wallets'.tr)
        : NestedScrollView(
            controller: scrollControllerManager.getController(
              ScrollControllerManager.walletScrollKey,
            ),
            headerSliverBuilder:
                (BuildContext context, bool innerBoxIsScrolled) {
                  return [
                    CustomCollapsingAppBar(
                      expandedHeight: 180,
                      child: Column(
                        children: [
                          Obx(
                            () => WalletHeaderSection(
                              title: 'total_value_of_my_wallets'.tr,
                              amount: walletController.walletTotalBalance.value
                                  .toToman(maxDigits: 0),
                              currency: 'toman'.tr,
                              isAmountFailed: isWalletFailed,
                              titleColor: lightColorScheme.onPrimary,
                              isAmountLoading: isWalletLoading,
                              onRetry: () async => fetchWalletsDetails(),
                              gradientColors: [
                                const Color(0xFF032F91),
                                lightColorScheme.primary,
                                lightColorScheme.primary,
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ];
                },
            body: Column(
              children: [
                const SizedBox(height: 24),
                Padding(
                  padding: globalMargin * 4,
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _handleDepositClick,
                          style: selectedButtonIndex == 0
                              ? roundedButtonStyle
                              : roundedButtonStyle.copyWith(
                                  backgroundColor: WidgetStateProperty.all(
                                    ColorSchemeFinder()
                                        .customColorsFinder()
                                        .secondaryContainerVariant,
                                  ),
                                ),
                          child: Text(
                            'deposit'.tr,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: selectedButtonIndex == 0
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton(
                          onPressed: _handleWithdrawClick,
                          style: selectedButtonIndex == 1
                              ? roundedButtonStyle
                              : roundedButtonStyle.copyWith(
                                  backgroundColor: WidgetStateProperty.all(
                                    ColorSchemeFinder()
                                        .customColorsFinder()
                                        .secondaryContainerVariant,
                                  ),
                                ),
                          child: Text(
                            'withdraw'.tr,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: selectedButtonIndex == 1
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (isWalletLoading) ...[
                  Expanded(
                    child: ListView(
                      children: [
                        CustomListShimmer(
                          itemCount: 2,
                          listItem: const WalletListItemShimmer(),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  if (isWalletFailed) ...[
                    CustomErrorWidget(
                      onRetry: () async => fetchWalletsDetails(),
                      ignoreHeightParameter: false,
                    ),
                  ] else ...[
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async => await fetchWalletsDetails(),
                        child: ListView.builder(
                          itemCount: wallets.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            if (index == 0) {
                              return Column(
                                children: [
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  'my_wallets'.tr,
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: theme
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                                const SizedBox(width: 8),
                                                if (walletController
                                                    .hasCryptoWallet)
                                                  CustomCheckBox(
                                                    title: 'just_with_value'.tr,
                                                    titlePosition: TextsController()
                                                        .getDirectionByLocale(),
                                                    checkboxValue:
                                                        showSmallAssets,
                                                    onChanged: (value) {
                                                      _filterSmallAssets();
                                                    },
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                      ),
                                      if (!walletController.hasCryptoWallet)
                                        const SizedBox(height: 12),
                                    ],
                                  ),
                                  WalletListItem(
                                    isRial: true,
                                    walletDetails: wallets[index],
                                  ),
                                ],
                              );
                            } else {
                              return WalletListItem(
                                walletDetails: wallets[index],
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          );
  }
}
