// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/crypto/crypto_polling_service.dart';
import '../../controllers/routes/app_navigator.dart';
import '../crypto/reset_crypto_related_values_params.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/crypto/crypto_search_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/stock_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto.dart';
import '/../models/route/routes_name.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/app_bar_icon/profile_icon.dart';
import '/../widgets/app_bar_icon/support_icon.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/crypto/crypto_details/crypto_details_section.dart';
import '/../widgets/crypto/crypto_details/crypto_final_price_section.dart';
import '/../widgets/crypto/crypto_list_modal.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/shimmer/crypto_details_screen_shimmer.dart';
import '/../widgets/trade_app_bar_section.dart';

class TradeBody extends StatefulWidget {
  final String? source;
  final String symbol;
  final bool isComeFromCalculator;
  final bool isComeFromOtherMainPages;
  final bool? didPaymentFailed;

  const TradeBody({
    super.key,
    required this.symbol,
    this.source,
    this.isComeFromCalculator = false,
    this.isComeFromOtherMainPages = false,
    this.didPaymentFailed,
  });

  @override
  State<TradeBody> createState() => _TradeBodyState();
}

class _TradeBodyState extends State<TradeBody> {
  bool isLoading = true;
  bool needBackButton = false;

  bool isBookmarkToggleLoading = false;

  bool hasGotBookmark = false;

  Crypto? crypto;

  Worker? loginWorker;

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  // BookmarkController bookmarkController = Get.find(
  //   tag: AllControllersKey.bookmarkControllerKey,
  // );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  CryptoSearchController searchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  StockController stockController = StockController();

  CryptoPollingService? cryptoPollingService;

  void initWorker() {
    loginWorker = ever(authController.isLoggedIn, (isLoggedIn) async {
      if (isLoggedIn) {
        //get default network
        await getDefaultNetwork();

        //get user custodial condition
        await cryptoCalculatorController.isUserHaveCustodial(
          symbol: widget.symbol,
        );
      }
    });
  }

  Future<void> getDefaultNetwork() async {
    if (crypto == null) return;
    //get default network if coin has custodial wallet
    await tradeController.getDefaultNetwork(crypto!.symbol);

    if (tradeController.defaultNetwork != null) {
      //calculate default network for using in save order request for custodial wallets
      cryptoCalculatorController.getTargetCustodialDefaultNetwork();
    }
  }

  @override
  void initState() {
    super.initState();
    initWorker();

    needBackButton =
        widget.isComeFromCalculator || widget.isComeFromOtherMainPages;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //fetch coin details
      await fetchDetails();
      //init polling service
      startPolling();
    });
  }

  @override
  void dispose() {
    // stop polling
    cryptoPollingService?.stopPolling();
    //remove polling service from crypto controller as well
    cryptoCalculatorController.removePollingService();
    // rest AllStockButtonUsed flag
    cryptoCalculatorController.isAllStockButtonUsed = false;
    loginWorker?.dispose();
    super.dispose();
  }

  //start polling service
  //get the exact minutes and start getting crypto details and update price according to new values and user inputs
  void startPolling() {
    customLogger.info("Start Polling in trade");
    //init polling service with symbol
    cryptoPollingService = CryptoPollingService(symbol: widget.symbol);

    //filling crypto calculator controller with polling service
    cryptoCalculatorController.cryptoPollingService = cryptoPollingService;

    //update crypto value on stream
    cryptoPollingService?.streamController.stream.listen((pollingCrypto) {
      if (pollingCrypto != null) {
        customLogger.warning("CRYPTO UPDATED");
        crypto = pollingCrypto;

        cryptoCalculatorController
          //init crypto again for other widgets usage
          ..initialCryptoDetails(pollingCrypto)
          //set qty value from earlier entered value to calculate final price again
          ..setQtyControllerText(cryptoCalculatorController.qtyController.text)
          //update lack of inventory value
          ..needToShowLackOfInventory();
      }
    });

    //start polling request
    cryptoPollingService?.startPolling();
  }

  Future<void> fetchDetails() async {
    setState(() {
      isLoading = true;
    });
    crypto = await tradeController.getCryptoDetails(symbol: widget.symbol);

    //set crypto values for detail usage
    if (crypto != null) {
      cryptoCalculatorController.initialCryptoDetails(crypto!);

      cryptoCalculatorController.resetCryptoRelatedValue(
        params: ResetCryptoRelatedValuesParams().defaultValues.copyWith(
          orderTypeReset: !widget.isComeFromCalculator,
          resetEnteredValues: !widget.isComeFromCalculator,
          networkReset: !widget.isComeFromCalculator,
          needPriceReset: !widget.isComeFromCalculator,
        ),
      );

      // get user custodial condition
      await cryptoCalculatorController.isUserHaveCustodial(
        symbol: widget.symbol,
      );

      if (authController.isAuth) {
        //get default network
        //(only for custodial wallet this api works, but since in [custodialChecker] function in cryptoCalculatorController
        //we need the default crypto network if present, we have to send this request ahead)
        await getDefaultNetwork();

        await Future.wait([
          // get stock notification status
          stockController.getStockNotificationStatus(crypto!.id),
        ]);
        // get bookmark status
        //hasGotBookmark = await bookmarkController.getBookmarks();
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  // bool isHaveBookmark() {
  //   if (hasGotBookmark) {
  //     return bookmarkController.isBookmarked(
  //       moduleSlug: CryptoModule.crypto.slug,
  //       productSlug: crypto?.slug ?? "",
  //     );
  //   }
  //   return false;
  // }

  void onBackButtonTap() {
    AppNavigator.go(
      route: Uri.parse(
        widget.source ?? '/${RoutesName.marketScreen}',
      ).toString(),
    );
  }

  // Future<void> toggleBookmark() async {
  //   setState(() {
  //     isBookmarkToggleLoading = true;
  //   });

  //   await bookmarkController.toggleBookmarks(
  //     searchResult: SearchResult(
  //       productName: crypto!.name,
  //       productId: crypto!.id,
  //       productSlug: crypto!.slug,
  //       productNameFa: crypto!.nameFa,
  //       productSymbol: crypto!.symbol,
  //       moduleName: CryptoModule.crypto.name,
  //       moduleId: CryptoModule.crypto.id,
  //       moduleSlug: CryptoModule.crypto.slug,
  //       imageUrl: crypto!.imageUrl,
  //       imageUrl16X9: crypto!.imageUrl,
  //     ),
  //   );
  //   setState(() {
  //     isBookmarkToggleLoading = false;
  //   });
  // }

  PreferredSizeWidget? _buildAppBar() {
    var theme = Theme.of(context);

    if (isLoading) {
      return AppBar(
        title: CustomItemShimmer(
          item: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 70,
                        height: 15,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 3,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 30,
                        height: 15,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 3,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        forceMaterialTransparency: true,
        automaticallyImplyLeading: false,
        leading: needBackButton
            ? CustomBackButton(onTap: () => onBackButtonTap())
            : null,
      );
    } else if (crypto == null) {
      return null;
    } else {
      return AppBar(
        forceMaterialTransparency: true,
        title: TradeAppBarSection(
          crypto: crypto!,
          needBackButton: needBackButton,
          onTap: () {
            CustomModalBottomSheet(
              bottomSheetModal: const CryptoListModal(),
              bottomSafeArea: false,
              enableDrag: false,
              actionOnCloseModal: (value) {
                if (value != null) {
                  //navigate to trade screen
                  AppNavigator.go(
                    route: "/${RoutesName.tradeScreen}/$value",
                    extra: {'source': AppNavigator.getCurrentUrl()},
                  );
                }
              },
            ).openBottomSheet(context: context);
          },
        ),
        titleSpacing: 0.0,
        automaticallyImplyLeading: false,
        leading: needBackButton
            ? CustomBackButton(onTap: () => onBackButtonTap())
            : null,
        actions: [
          //not showing toggle bookmark if not authenticated
          // if (authController.isAuth)
          //   Padding(
          //     padding: globalMargin * 3,
          //     child: SizedBox(
          //       height: 24,
          //       width: 24,
          //       child: GetBuilder(
          //         init: bookmarkController,
          //         builder: (_) {
          //           return IconButton(
          //             splashColor: Colors.transparent,
          //             highlightColor: Colors.transparent,
          //             onPressed: () async {
          //               if (!isBookmarkToggleLoading) {
          //                 await toggleBookmark();
          //               }
          //             },
          //             icon: isBookmarkToggleLoading
          //                 ? SpinKitThreeBounce(
          //                     color: theme.colorScheme.primary,
          //                     size: 12,
          //                   )
          //                 : isHaveBookmark()
          //                     ? Icon(
          //                         Iconsax.star_1_bold,
          //                         color: theme.colorScheme.primary,
          //                         size: 24,
          //                       )
          //                     : Icon(
          //                         Iconsax.star_linear,
          //                         color: theme.colorScheme.onSurface,
          //                         size: 24,
          //                       ),
          //           );
          //         },
          //       ),
          //     ),
          //   ),
          const ProfileIcon(), const SupportIcon(),
        ],

        bottom: BottomAppBarSection(
          isDivider: true,
          rxLoading: cryptoCalculatorController.isSaveOrderLoading,
        ),
      );
    }
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        }
      },
      appBar: _buildAppBar(),
      onRefresh: () async {
        customLogger.warning("CRYPTO REFRESHED");

        cryptoPollingService?.isPollingLoading.value = true;
        final updatedCrypto = await tradeController.getCryptoDetails(
          symbol: widget.symbol,
        );

        if (updatedCrypto == null) {
          return;
        }
        cryptoCalculatorController
          //init crypto again for other widgets usage
          ..initialCryptoDetails(updatedCrypto)
          //set qty value from earlier entered value to calculate final price again
          ..setQtyControllerText(cryptoCalculatorController.qtyController.text)
          //update lack of inventory value
          ..needToShowLackOfInventory();

        cryptoPollingService?.isPollingLoading.value = false;
      },
      appBarBackButtonTap: () => onBackButtonTap(),
      bodyBuilder: (context) =>
          CryptoDetailsSection(didPaymentFailed: widget.didPaymentFailed),
      isContentFailed: crypto == null,
      errorBuilder: (context) => CustomErrorWidget(
        onRetry: () async {
          await fetchDetails();
        },
      ),
      bottomSheetBackgroundColor: theme.colorScheme.secondaryContainer
          .withValues(alpha: 0.05),
      bottomSheet: CryptoFinalPriceSection(
        stockController: stockController,
        cryptoPollingService: cryptoPollingService,
      ),
      bottomSheetPaddingBottom: 16,
      isContentLoading: isLoading,
      loadingBuilder: (context) =>
          const Center(child: CryptoDetailsScreenShimmer()),
    );
  }
}
