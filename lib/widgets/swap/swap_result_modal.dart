// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/swap/swap_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../../models/swap/swap_data.dart';
import '../../res/assets.dart';
import '../../res/common/button_style.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/row_column_item_section.dart';

class SwapResultModal extends StatefulWidget {
  const SwapResultModal({super.key});

  @override
  State<SwapResultModal> createState() => _SwapResultModalState();
}

class _SwapResultModalState extends State<SwapResultModal> {
  SwapController swapController = Get.find(
    tag: AllControllersKey.swapControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    SwapData swapData = swapController.swapData.value!;
    TextStyle? valueTextStyle = theme.textTheme.labelMedium;

    return ListView(
      padding: globalMargin * 5,
      shrinkWrap: true,
      children: [
        SvgPicture.asset(
          width: 100,
          height: 100,
          Get.find<AssetsController>(
            tag: AllControllersKey.assetsControllerKey,
          ).getAsset(Assets.of(context).images.svgs.swap_success_svg),
        ),
        const SizedBox(height: 24),
        Text(
          'Your_swap_request_is_being_reviewed'.tr,
          textAlign: .center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          textAlign: .center,
          'swap_request_result_detail'.tr,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              width: 1.5,
              color: theme.colorScheme.outlineVariant,
            ),
            borderRadius: globalBorderRadius * 2,
          ),
          padding: globalMargin * 4,
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              const SizedBox(height: 16),
              Text(
                'swap_details'.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              RowColumnItemSection(
                title: 'swap_volume'.tr,
                needDivider: false,
                value: Wrap(
                  crossAxisAlignment: .center,
                  alignment: .end,
                  children: [
                    Text(
                      '${swapData.destinationToken} ${swapController.changeAmountValue(swapData.destinationAmount)}',
                      style: valueTextStyle,
                      textAlign: TextAlign.end,
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${swapData.sourceToken} ${swapController.changeAmountValue(swapData.sourceAmount)}',
                      style: valueTextStyle,
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              RowColumnItemSection(
                title: 'swap_rate'.tr,
                needDivider: false,
                value: Row(
                  mainAxisAlignment: .end,
                  children: [
                    Text(
                      '${swapController.changeAmountValue(swapData.exchangeRate)} ${swapData.destinationToken}',
                      style: valueTextStyle,
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.drag_handle_sharp, size: 18),
                    const SizedBox(width: 4),
                    RichText(
                      textAlign: .start,
                      textDirection: .ltr,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${swapData.sourceToken} ',
                            style: valueTextStyle,
                          ),
                          TextSpan(
                            text: TextsController().convertDigitsByLocale('1'),
                            style: valueTextStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              RowColumnItemSection(
                title: 'swap_fee'.tr,
                needDivider: false,
                value: Text(
                  '${swapData.sourceToken} ${swapController.changeAmountValue(swapData.fee)}',
                  style: valueTextStyle,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: buttonStyle.copyWith(
                  side: WidgetStateProperty.all<BorderSide>(
                    BorderSide(color: theme.colorScheme.primary),
                  ),
                ),
                onPressed: () => AppNavigator.goNamed(
                  routeName: RoutesName.swapHistoryScreen,
                ),
                child: Text('swap_history'.tr),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: buttonStyle,
                onPressed: () => AppNavigator.pop(),
                child: Text('understand'.tr),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),
      ],
    );
  }
}
