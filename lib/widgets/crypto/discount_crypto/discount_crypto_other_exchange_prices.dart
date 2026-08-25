// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../models/crypto/discount_coin/other_exchange_price.dart';
import '/../controllers/assets_controller.dart';
import '/../controllers/crypto/discount_crypto_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/key/all_controllers_key.dart';

class DiscountCryptoOtherExchangePrices extends StatefulWidget {
  final List<OtherExchangePrice> otherExchangePrice;

  const DiscountCryptoOtherExchangePrices({
    super.key,
    required this.otherExchangePrice,
  });

  @override
  State<DiscountCryptoOtherExchangePrices> createState() =>
      _DiscountCryptoOtherExchangePricesState();
}

class _DiscountCryptoOtherExchangePricesState
    extends State<DiscountCryptoOtherExchangePrices> {
  Map<String, String> exchangeSvg = {};

  String? exchangeSvgName(int index) =>
      exchangeSvg[widget.otherExchangePrice[index].exchangeFaName];

  DiscountCryptoController discountCryptoController = Get.find(
    tag: AllControllersKey.discountCryptoControllerKey,
  );

  AssetsController assetsController = Get.find<AssetsController>(
    tag: AllControllersKey.assetsControllerKey,
  );

  // Create exchange images from name of image
  void initExchangeImage() {
    exchangeSvg = {
      'wallex'.tr: Assets.of(context).images.svgs.wallex_svg,
      'nobitex'.tr: Assets.of(context).images.svgs.nobitex_svg,
      'ramzinex'.tr: Assets.of(context).images.svgs.ramzinex_svg,
      'iran_exchange'.tr: Assets.of(context).images.svgs.irx_svg,
      'tether_land'.tr: Assets.of(context).images.svgs.tetherland_svg,
      'aban_tether'.tr: Assets.of(context).images.svgs.abantether_svg,
    };

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Create table other exchange images
      initExchangeImage();
    });
  }

  Widget get _bestPriceSection {
    ThemeData theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: ColorSchemeFinder().customColorsFinder().successContainer,
        borderRadius: globalBorderRadius * 5,
      ),
      padding: globalMargin * 2,
      child: Column(
        children: [
          const SizedBox(height: 2),
          Text('best_price'.tr, style: theme.textTheme.labelSmall),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.secondaryContainer),
        borderRadius: globalBorderRadius * 1.5,
      ),
      child: Column(
        children: [
          // Header section
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(
                alpha: 0.5,
              ),
              borderRadius: BorderRadius.only(
                topLeft: globalBorderRadius.topLeft * 1.5,
                topRight: globalBorderRadius.topRight * 1.5,
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: globalMargin * 3,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'price_in_other_exchange'.tr,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Divider(height: 0, color: theme.colorScheme.secondaryContainer),
          const SizedBox(height: 12),
          // Exchange list section
          ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: widget.otherExchangePrice.length,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (BuildContext context, int index) {
              return Divider(
                height: 30,
                thickness: 1,
                color: theme.colorScheme.secondaryContainer,
              );
            },
            itemBuilder: (BuildContext context, int index) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 20,
                              child: Text(
                                TextsController().convertDigitsByLocale(
                                  (index + 1).toString(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 25,
                              height: 25,
                              child: exchangeSvgName(index) != null
                                  ? SvgPicture.asset(
                                      fit: BoxFit.contain,
                                      assetsController.getAsset(
                                        exchangeSvgName(index)!,
                                      ),
                                    )
                                  : Image.asset(
                                      fit: BoxFit.contain,
                                      assetsController.getAsset(
                                        Assets.of(context).images.default_png,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget
                                        .otherExchangePrice[index]
                                        .exchangeFaName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  if (index == 0) ...[_bestPriceSection],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: RichText(
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: TextsController().convertDigitsByLocale(
                                  widget.otherExchangePrice[index].price
                                      .toStringAsFixed(0)
                                      .toToman()
                                      .seRagham(),
                                ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              TextSpan(
                                text: '  ${'toman'.tr}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
