// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../res/key/all_controllers_key.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import '/../res/common/color_scheme.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';

class WalletHeaderSection extends StatefulWidget {
  final String title;
  final Color titleColor;

  final String amount;
  final String currency;
  final bool isAmountLoading;
  final bool isAmountFailed;
  final VoidCallback onRetry;

  //use gradientColors if you want gradient background
  //use backgroundColor if you want solid background
  final List<Color>? gradientColors;
  final Color? backgroundColor;

  const WalletHeaderSection({
    super.key,
    required this.title,
    required this.amount,
    required this.onRetry,
    required this.currency,
    required this.isAmountFailed,
    required this.isAmountLoading,
    this.gradientColors,
    this.backgroundColor,
    required this.titleColor,
  });

  @override
  State<WalletHeaderSection> createState() => _WalletHeaderSectionState();
}

class _WalletHeaderSectionState extends State<WalletHeaderSection> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    AssetsController assetsController = Get.find(
      tag: AllControllersKey.assetsControllerKey,
    );

    return Column(
      children: [
        const SizedBox(height: 24),
        Container(
          width: width,
          height: 150,
          margin: globalMargin * 4,
          decoration: widget.gradientColors != null
              ? BoxDecoration(
                  gradient: LinearGradient(
                    stops: const [0, 51, 100],
                    colors: widget.gradientColors ?? [],
                  ),
                  borderRadius: globalBorderRadius * 3,
                )
              : BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: globalBorderRadius * 3,
                ),
          child: Stack(
            children: [
              Positioned(
                top: -50,
                right: -30,
                child: SvgPicture.asset(
                  fit: BoxFit.fill,
                  assetsController.getAsset(
                    Assets.of(context).images.svgs.wallet_header_up_svg,
                  ),
                ),
              ),
              Positioned(
                bottom: -60,
                left: -20,
                child: Opacity(
                  opacity: 0.2,
                  child: SvgPicture.asset(
                    fit: BoxFit.fill,
                    assetsController.getAsset(
                      Assets.of(context).images.svgs.wallet_header_down_svg,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: globalMarginAll * 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: widget.titleColor,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (widget.isAmountLoading) ...[
                          SpinKitThreeBounce(
                            size: 20,
                            color: lightColorScheme.onPrimary,
                          ),
                        ] else ...[
                          if (widget.isAmountFailed) ...[
                            MiniCustomErrorWidget(
                              onRetry: widget.onRetry,
                              textColor: theme.colorScheme.onPrimary,
                            ),
                          ] else ...[
                            Flexible(
                              child: Text(
                                TextsController()
                                    .convertDigitsByLocale(widget.amount)
                                    .seRagham(),
                                textAlign: TextAlign.end,
                                style: widget.amount.length > 10
                                    ? theme.textTheme.headlineSmall?.copyWith(
                                        color: lightColorScheme.onPrimary,
                                      )
                                    : theme.textTheme.displaySmall?.copyWith(
                                        color: lightColorScheme.onPrimary,
                                      ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.currency,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: lightColorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
