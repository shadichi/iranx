// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/crypto/trade_controller.dart';
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/common/button_style.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/shimmer/portfolio_item_shimmer.dart';
import 'home_portfolio_item.dart';

class HomePortfolioSection extends StatefulWidget {
  const HomePortfolioSection({super.key});

  @override
  State<HomePortfolioSection> createState() => _HomePortfolioSectionState();
}

class _HomePortfolioSectionState extends State<HomePortfolioSection>
    with AutomaticKeepAliveClientMixin {
  Worker? worker;

  bool isLoading = false;
  bool isFailed = false;

  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  //fetch user wallet total balance
  Future<void> _fetchWalletsDetails() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });
    try {
      await walletController.isWalletEnable();
      if (walletController.hasRialWallet || walletController.hasCryptoWallet) {
        bool isSuccess = await walletController.getWalletDetails();
        if (isSuccess) {
          await cryptoCalculatorController.calculateCryptoInventory(
            //default crypto for this section is fixed to USDT
            symbol: usdtSymbol,
            balance: walletController.walletTotalBalance.value,
          );
        }
        setState(() {
          isFailed = !isSuccess;
        });
      }
    } catch (e) {
      //FIXME: change isWalletEnable return type to bool
      setState(() {
        isFailed = true;
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (authController.isAuth) {
        await _fetchWalletsDetails();
      }
    });
    worker = ever(authController.isLoggedIn, (isLoggedIn) async {
      if (isLoggedIn) await _fetchWalletsDetails();
    });
    super.initState();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void dispose() {
    worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    var theme = Theme.of(context);

    if (authController.isAuth) {
      return Container(
        margin: globalMargin * 4,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: globalBorderRadius * 2,
        ),
        child: Column(
          children: [
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: globalMargin * 4,
                  child: Text(
                    'total_value_of_your_portfolio'.tr,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Padding(
                  padding: globalMargin,
                  child: isFailed
                      ? MiniCustomErrorWidget(
                          onRetry: () => _fetchWalletsDetails(),
                        )
                      : TextButton(
                          onPressed: () {
                            AppNavigator.goNamed(
                              routeName: RoutesName.walletScreen,
                            );
                          },
                          style: buttonStyle.copyWith(
                            shape:
                                WidgetStateProperty.all<RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: globalBorderRadius * 2,
                                  ),
                                ),
                          ),
                          child: Text(
                            'see_all'.tr,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                ),
              ],
            ),
            Padding(
              padding: globalMargin * 4,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  isLoading
                      ? const PortfolioItemShimmer()
                      : Obx(
                          () => HomePortfolioItem(
                            needDivider:
                                cryptoCalculatorController
                                        .portfolioCryptoPrice
                                        .value !=
                                    '' &&
                                cryptoCalculatorController.portfolioCrypto !=
                                    null,
                            titleText: 'be_currency'.trParams({
                              'currency': 'toman'.tr,
                            }),
                            value:
                                '${TextsController().convertDigitsByLocale(walletController.walletTotalBalance.value.toToman(maxDigits: 0).seRagham())}  ${'toman'.tr}',
                          ),
                        ),
                  if (isLoading) ...[
                    const SizedBox(height: 16),
                    const PortfolioItemShimmer(needDivider: false),
                  ] else ...[
                    if (cryptoCalculatorController.portfolioCryptoPrice.value !=
                            '' &&
                        cryptoCalculatorController.portfolioCrypto != null) ...[
                      const SizedBox(height: 16),
                      Obx(
                        () => HomePortfolioItem(
                          needDivider: false,
                          titleText: 'be_currency'.trParams({
                            'currency':
                                cryptoCalculatorController
                                    .portfolioCrypto
                                    ?.nameFa ??
                                "",
                          }),
                          value:
                              '${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoCalculatorController.portfolioCryptoPrice.value.seRagham()))}  ${cryptoCalculatorController.portfolioCrypto?.nameFa}',
                          icon: cryptoCalculatorController
                              .portfolioCrypto
                              ?.imageUrl,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    } else {
      return const SizedBox();
    }
  }

  @override
  bool get wantKeepAlive => true;
}
