// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/alert/alert_type.dart';
import '../../models/crypto/discount_coin/other_exchange_price.dart';
import '../../res/assets.dart';
import '../../res/enum/alert_types.dart';
import '../../widgets/alert/custom_alert.dart';
import '../../widgets/common/custom_no_item_section.dart';
import '../../widgets/crypto/discount_crypto/discount_crypto_other_exchange_prices.dart';
import '/../controllers/crypto/discount_crypto_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/custom_translation_parser.dart';
import '/../widgets/crypto/discount_crypto/discount_crypto_calculator_section.dart';
import '/../widgets/main_app_bar_section.dart';
import '/../widgets/shimmer/discount_crypto_calculator_shimmer.dart';
import '/../widgets/shimmer/other_exchange_price_shimmer.dart';

class DiscountCryptoScreen extends StatefulWidget {
  final String? symbol;
  final String? source;

  final bool? didPaymentFailed;

  const DiscountCryptoScreen({
    super.key,
    this.symbol,
    this.source,
    this.didPaymentFailed,
  });

  @override
  State<DiscountCryptoScreen> createState() => _DiscountCryptoScreenState();
}

class _DiscountCryptoScreenState extends State<DiscountCryptoScreen> {
  DiscountCryptoController discountCryptoController = Get.put(
    DiscountCryptoController(),
    tag: AllControllersKey.discountCryptoControllerKey,
  );
  List<OtherExchangePrice>? otherExchangePrice;

  String? symbol;
  bool isLoading = true;
  bool getCryptoDetailResult = false;
  bool loadDefaultNetwork = true;

  bool didPaymentFailedDismissed = false;

  List<String> descriptionText = [
    'fixed_and_unlimited_rate',
    'variable_and_capped_rate',
    'ease_of_purchase',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchNeededDetails();
    });
  }

  @override
  void dispose() {
    discountCryptoController.dispose();
    super.dispose();
  }

  // 1. Fetch discount coin
  // 2. Fetch product by slug that we give from previous api
  // 3. Fetch other exchange prices
  Future<void> _fetchNeededDetails() async {
    setState(() {
      isLoading = true;
      getCryptoDetailResult = false;
    });

    await Future.wait([
      // Fetch discount crypto detail first
      _fetchDiscountCrypto(),
      // Fetch other exchange price
      _fetchOtherExchangePrice(),
    ]);

    // Fetch selected crypto detail
    getCryptoDetailResult = await discountCryptoController.getCryptoDetails(
      symbol: symbol ?? '',
    );
    if (getCryptoDetailResult) {
      loadDefaultNetwork = await discountCryptoController
          .fillValuesInCryptoCalculatorController();
    }

    setState(() => isLoading = false);
  }

  Future<void> _fetchDiscountCrypto() async {
    await discountCryptoController.getDiscountCrypto(
      inputs: StrapiRequestInput(filters: {}, populate: '*'),
    );

    // Fill symbol from slug or widget symbol

    symbol = discountCryptoController.discountSymbol;
  }

  Future<void> _fetchOtherExchangePrice() async {
    List<OtherExchangePrice>? result = await discountCryptoController
        .getOtherExchangePrice();

    if (result != null) {
      // Sort list base on price
      result.sort((a, b) => a.price.compareTo(b.price));
      otherExchangePrice = result;
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        }
      },
      appBar: MainAppBarSection(
        context: context,
        needProfile: false,
        needSupport: true,
        needBackButton: true,
        titleSpacing: 0,
        title: 'buy_crypto_with_discount'.trParams({
          'crypto': getCryptoDetailResult
              ? discountCryptoController.crypto?.nameFa ?? ''
              : '',
        }),
        onTap: () {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        },
        rxLoading: discountCryptoController.saveOrderLoading,
      ),
      isSafeAreaBottom: false,
      isContentFailed:
          !isLoading && (!getCryptoDetailResult || !loadDefaultNetwork),
      isContentLoading: isLoading,
      loadingBuilder: (context) => ListView(
        shrinkWrap: true,
        padding: globalMargin * 4,
        children: const [
          SizedBox(height: 16),
          DiscountCryptoCalculatorShimmer(),
          SizedBox(height: 16),
          OtherExchangePriceShimmer(),
        ],
      ),
      errorBuilder: (BuildContext context) =>
          CustomErrorWidget(onRetry: _fetchNeededDetails),
      onRefresh: _fetchNeededDetails,
      bodyBuilder: (BuildContext context) {
        return discountCryptoController.discountCoin?.isActive == false
            ? CustomNoItemSection(
                svg: Get.find<AssetsController>(
                  tag: AllControllersKey.assetsControllerKey,
                ).getAsset(Assets.of(context).images.svgs.not_found_svg),
                text: 'this_service_not_available'.tr,
              )
            : ListView(
                shrinkWrap: true,
                padding: globalMargin * 4,
                children: [
                  //show error if payment time finished
                  if ((widget.didPaymentFailed ?? false) &&
                      !didPaymentFailedDismissed) ...[
                    const SizedBox(height: 24),
                    CustomAlert(
                      alertType: AlertType(
                        type: AlertTypes.fail,
                        alertTitle: 'failed_purchase'.tr,
                        alertDesc: 'please_retry_purchase'.tr,
                        button: null,
                      ),
                      needIcon: false,
                      onDismiss: () {
                        setState(() {
                          didPaymentFailedDismissed = true;
                        });
                      },
                    ),
                  ],

                  // Calculator section
                  const SizedBox(height: 16),
                  DiscountCryptoCalculatorSection(
                    reFetchCryptoScreen: _fetchNeededDetails,
                  ),
                  const SizedBox(height: 16),

                  // Other exchange price section
                  // Error scenario is no need to be handled here
                  if (otherExchangePrice != null) ...[
                    DiscountCryptoOtherExchangePrices(
                      otherExchangePrice: otherExchangePrice!,
                    ),
                    // Description text section
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      padding: globalMargin,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: descriptionText.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Column(
                          children: [
                            CustomTranslationParser(
                              message: descriptionText[index].tr,
                              textStyle: theme.textTheme.bodyMedium?.copyWith(
                                height: 2,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 150),
                  ],
                ],
              );
      },
    );
  }
}
