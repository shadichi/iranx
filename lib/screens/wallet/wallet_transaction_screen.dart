// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/scroll_controller_manager.dart';
import '../../models/scroll_back_to_top_params.dart';
import '../../res/iconsax.dart';
import '../../widgets/app_bar_icon/support_icon.dart';
import '../../widgets/common/mini_custom_error_widget.dart';
import '../../widgets/wallet/withdraw/otp/submit_wallet_otp_section.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/wallet/transaction/wallet_transaction.dart';
import '/../models/wallet/wallet_details.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';
import '/../res/common/color_scheme.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/dominant_color_extractor.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/purchase_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/collapsing_appbar/custom_collapsing_appbar.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/wallet_header_shimmer.dart';
import '/../widgets/shimmer/wallet_transaction_item_shimmer.dart';
import '/../widgets/wallet/choose_deposit_type/select_wallet_charge_method_modal.dart';
import '/../widgets/wallet/transaction/wallet_transaction_list_item.dart';
import '/../widgets/wallet/wallet_header_section.dart';

class WalletTransactionScreen extends StatefulWidget {
  final String? source;
  final String? symbol;
  final bool isComeFromPaymentStatus;

  const WalletTransactionScreen({
    super.key,
    this.source,
    this.symbol,
    this.isComeFromPaymentStatus = false,
  });

  @override
  State<WalletTransactionScreen> createState() =>
      _WalletTransactionScreenState();
}

class _WalletTransactionScreenState extends State<WalletTransactionScreen> {
  bool isRial = false;
  bool isFabVisible = false;
  bool isWalletFailed = false;
  bool isWalletLoading = false;
  bool isHeaderLoading = false;

  bool isDepositActive = false;
  bool isWithdrawActive = false;

  //use for selected button color
  int selectedButtonIndex = -1;

  WalletDetails? walletDetails;
  Color? headerBackgroundColor;

  late ScrollController _scrollController;

  PagingController<int, WalletTransaction> get _pagingController =>
      walletController.walletTransactionsPagingController;

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  ScrollControllerManager scrollControllerManager = Get.find(
    tag: AllControllersKey.scrollControllerManagerKey,
  );

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void initState() {
    super.initState();
    isRial = widget.symbol == WalletController.rialSymbol;
    walletController.configureWalletTransactionsPaging(
      isRial: isRial,
      symbol: widget.symbol,
    );

    handleScrollController();
    _scrollController.addListener(_handleScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchWalletsDetails();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  //fill scroll controller with controller manager
  void handleScrollController() {
    _scrollController = scrollControllerManager.getController(
      ScrollControllerManager.walletTransactionScrollKey,
    );
  }

  void _handleScroll() {
    // Check if we're at the top (or near the top) of the scroll view
    bool isAtTop =
        _scrollController.offset <= 100; // Adjust threshold as needed
    bool shouldShowFab = !isAtTop && _scrollController.offset > 0;

    if (shouldShowFab != isFabVisible) {
      setState(() {
        isFabVisible = shouldShowFab;
      });
    }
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

  //fetch this api just if user load wallet page by url
  Future<void> _fetchWalletsDetails() async {
    isRial = widget.symbol == WalletController.rialSymbol;
    walletController.configureWalletTransactionsPaging(
      isRial: isRial,
      symbol: widget.symbol,
    );

    setState(() {
      isWalletLoading = true;
      isWalletFailed = false;
    });
    await walletController.isWalletEnable();
    //if has rial or crypto wallet, fetch details
    if (walletController.hasRialWallet || walletController.hasCryptoWallet) {
      await walletController.getWalletDetails(isFromWallet: false).then((
        isSuccess,
      ) async {
        if (!isSuccess) {
          isWalletFailed = true;

          showSnackBar(
            title: 'error'.tr,
            message: walletController.apiMessage,
            type: SnackBarType.fail,
          );
        } else {
          walletDetails = walletController.selectedWalletDetails
              .firstWhereOrNull((wallet) => wallet.symbol == widget.symbol);

          //Check if withdraw or deposit is active
          //true by default in rial
          isDepositActive = isRial
              ? true
              : walletDetails?.deposits?.isActive ?? false;
          isWithdrawActive = isRial
              ? true
              : walletDetails?.withdrawal?.isActive ?? false;

          isWalletFailed = walletDetails == null;

          if (walletDetails != null) {
            //load background color for header
            _extractDominantColor(walletDetails?.logo ?? nullString);
          }
        }
      });
    } else {
      isWalletFailed = true;
    }
    setState(() {
      isWalletLoading = false;
    });
  }

  Future<void> _extractDominantColor(String logo) async {
    setState(() {
      isHeaderLoading = true;
    });
    if (logo != nullString) {
      try {
        final color = await DominantColorExtractor.fromNetworkImage(logo);
        headerBackgroundColor = color;
      } catch (error) {
        headerBackgroundColor = null;
        error.printError();
      }
    }
    setState(() {
      isHeaderLoading = false;
    });
  }

  void _onDepositButtonClick() {
    if (widget.symbol == null) return;

    //do nothing if deposit is not active
    if (!isDepositActive) return;

    //navigate to rial online charge
    if (widget.symbol == WalletController.rialSymbol) {
      setSelectedIndex(0);
      CustomModalBottomSheet(
        bottomSheetModal: const SelectWalletChargeMethodModal(),
        actionOnCloseModal: (context) {
          setSelectedIndex(-1);
        },
      ).openBottomSheet(context: context);
    } else {
      AppNavigator.goNamed(
        routeName: RoutesName.cryptoDepositScreen,
        queryParameters: {"symbol": widget.symbol},
        extra: {"source": AppNavigator.getCurrentUrl()},
      );
    }
  }

  void _onWithdrawButtonClick() {
    //do nothing if deposit is not active
    if (!isWithdrawActive) return;

    if (widget.symbol == WalletController.rialSymbol) {
      AppNavigator.goNamed(
        routeName: RoutesName.tomanWithdrawScreen,
        extra: {'source': AppNavigator.getCurrentUrl()},
      );
    } else {
      AppNavigator.goNamed(
        routeName: RoutesName.cryptoWithdrawScreen,
        queryParameters: {'symbol': widget.symbol},
        extra: {'source': AppNavigator.getCurrentUrl()},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      isSafeAreaBottom: false,
      appBar: AppBar(
        leading: CustomBackButton(
          onTap: () => AppNavigator.go(
            route: widget.source ?? "/${RoutesName.walletScreen}",
          ),
        ),
        title: Text(
          'wallet_currency'.trParams({'currency': walletDetails?.nameFa ?? ""}),
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: const [SupportIcon()],
        bottom: const BottomAppBarSection(isDivider: true),
      ),
      onRefresh: () {
        _fetchWalletsDetails();
        _pagingController.refresh();
      },
      bodyBuilder: (BuildContext context) {
        return NestedScrollView(
          controller: _scrollController,
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return [
              CustomCollapsingAppBar(
                expandedHeight: 180,
                child: isHeaderLoading || isWalletLoading
                    ? const WalletHeaderShimmer()
                    : headerBackgroundColor != null
                    ? WalletHeaderSection(
                        title: 'wallet_transaction_balance'.trParams({
                          'currency': walletDetails?.nameFa ?? "",
                        }),
                        amount: walletDetails?.qty ?? "",
                        currency: walletDetails?.nameFa ?? "",
                        titleColor: lightColorScheme.onPrimary,
                        isAmountFailed: isWalletFailed,
                        isAmountLoading: isWalletLoading,
                        backgroundColor: headerBackgroundColor,
                        onRetry: () async {
                          _pagingController.refresh();
                          await _fetchWalletsDetails();
                        },
                      )
                    : WalletHeaderSection(
                        title: 'wallet_transaction_balance'.trParams({
                          'currency': walletDetails?.nameFa ?? '',
                        }),
                        amount:
                            walletDetails?.price.toToman(maxDigits: 0) ?? '',
                        currency: walletDetails?.nameFa ?? "",
                        titleColor: lightColorScheme.onPrimary,
                        isAmountFailed: isWalletFailed,
                        isAmountLoading: isWalletLoading,
                        gradientColors: [
                          const Color(0xFF032F91),
                          lightColorScheme.primary,
                          lightColorScheme.primary,
                        ],
                        onRetry: () async {
                          _pagingController.refresh();
                          await _fetchWalletsDetails();
                        },
                      ),
              ),
            ];
          },
          body: Column(
            children: [
              Padding(
                padding: globalMargin * 4,
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: _onDepositButtonClick,
                            style: selectedButtonIndex == 0
                                ? roundedButtonStyle
                                : roundedButtonStyle.copyWith(
                                    backgroundColor: WidgetStateProperty.all(
                                      !isDepositActive
                                          ? theme.colorScheme.outlineVariant
                                                .withValues(alpha: 0.3)
                                          : ColorSchemeFinder()
                                                .customColorsFinder()
                                                .secondaryContainerVariant,
                                    ),
                                  ),
                            child: Text(
                              'deposit'.tr,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: !isDepositActive
                                    ? theme.colorScheme.outline.withValues(
                                        alpha: 0.5,
                                      )
                                    : selectedButtonIndex == 0
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FilledButton(
                            onPressed: _onWithdrawButtonClick,
                            style: roundedButtonStyle.copyWith(
                              backgroundColor: WidgetStateProperty.all(
                                !isWithdrawActive
                                    ? theme.colorScheme.outlineVariant
                                          .withValues(alpha: 0.3)
                                    : ColorSchemeFinder()
                                          .customColorsFinder()
                                          .secondaryContainerVariant,
                              ),
                            ),
                            child: Text(
                              'withdraw'.tr,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: !isWithdrawActive
                                    ? theme.colorScheme.outline.withValues(
                                        alpha: 0.5,
                                      )
                                    : theme.colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Expanded(
                child: PagingListener(
                  controller: _pagingController,
                  builder: (context, state, fetchNextPage) =>
                      PagedListView.separated(
                        separatorBuilder: (context, index) {
                          return const SizedBox(height: 16);
                        },
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        state: state,
                        fetchNextPage: fetchNextPage,
                        builderDelegate:
                            PagedChildBuilderDelegate<WalletTransaction>(
                              itemBuilder: (context, transaction, index) {
                                return WalletTransactionListItem(
                                  walletTransaction: transaction,
                                  onPaymentTap: () {
                                    //TODO: navigate to payment detail screen
                                    CustomModalBottomSheet(
                                      bottomSheetModal: Padding(
                                        padding: globalMargin * 4,
                                        child: ListView(
                                          shrinkWrap: true,
                                          children: const [
                                            SubmitWalletOtpSection(
                                              isComeFromWalletTransaction: true,
                                              purchaseType: PurchaseType.buy,
                                            ),
                                            SizedBox(height: 16),
                                          ],
                                        ),
                                      ),
                                      actionOnCloseModal: (_) =>
                                          _fetchWalletsDetails(),
                                    ).openBottomSheet(context: context);
                                  },
                                );
                              },
                              firstPageProgressIndicatorBuilder: (context) {
                                return CustomListShimmer(
                                  listItem:
                                      const WalletTransactionItemShimmer(),
                                );
                              },
                              newPageProgressIndicatorBuilder: (context) {
                                return const CustomItemShimmer(
                                  item: WalletTransactionItemShimmer(),
                                );
                              },
                              newPageErrorIndicatorBuilder: (context) {
                                return MiniCustomErrorWidget(
                                  onRetry: _pagingController.fetchNextPage,
                                );
                              },
                              firstPageErrorIndicatorBuilder: (context) {
                                return CustomErrorWidget(
                                  onRetry: () => _pagingController.refresh(),
                                  ignoreHeightParameter: false,
                                );
                              },
                              noItemsFoundIndicatorBuilder: (context) {
                                return CustomNoItemSection(
                                  svg:
                                      Get.find<AssetsController>(
                                        tag: AllControllersKey
                                            .assetsControllerKey,
                                      ).getAsset(
                                        Assets.of(context)
                                            .images
                                            .svgs
                                            .wallet_transactions_no_item_svg,
                                      ),
                                  text: 'no_transaction_found'.trParams({
                                    'currency': walletDetails?.nameFa ?? '',
                                  }),
                                );
                              },
                              noMoreItemsIndicatorBuilder: (context) {
                                return Text(
                                  'no_more_transactions'.tr,
                                  textAlign: .center,
                                  style: theme.textTheme.bodyMedium,
                                );
                              },
                            ),
                      ),
                ),
              ),
            ],
          ),
        );
      },
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: isFabVisible
          ? FloatingActionButton(
              onPressed: () {
                scrollControllerManager.scrollBackToTop(
                  params: ScrollBackToTopParams(
                    key: ScrollControllerManager.walletTransactionScrollKey,
                    scrollDuration: const Duration(milliseconds: 300),
                  ),
                );
              },
              child: Icon(
                Iconsax.arrow_up_2_linear,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            )
          : null,
    );
  }
}
