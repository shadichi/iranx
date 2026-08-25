// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/swap/swap_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../res/key/all_controllers_key.dart';
import '../shimmer/base/custom_item_shimmer.dart';

class SwapMinMaxSection extends StatefulWidget {
  const SwapMinMaxSection({super.key});

  @override
  State<SwapMinMaxSection> createState() => _SwapMinMaxSectionState();
}

class _SwapMinMaxSectionState extends State<SwapMinMaxSection> {
  SwapController swapController = Get.find(
    tag: AllControllersKey.swapControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Obx(() {
      if (swapController.selectedDestinationCurrency.value == null) {
        return const SizedBox.shrink();
      }

      (num, num) result = swapController.getSourceMinMaxAmount();
      num minAmount = result.$1;
      num maxAmount = result.$2;

      return Expanded(
        child: Column(
          crossAxisAlignment: .start,
          children: [
            const SizedBox(height: 8),
            Obx(
              () => swapController.isReversingCurrencies.value
                  ? Row(
                      children: [
                        const SizedBox(width: 16),
                        CustomItemShimmer(
                          item: Container(
                            height: 32,
                            width: 100,
                            decoration: BoxDecoration(
                              borderRadius: globalBorderRadius * 1.5,
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                        ),
                      ],
                    )
                  : AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const SizedBox(width: 16),
                              if (swapController
                                      .enterAmountIsLessThanMinAmount
                                      .value ||
                                  swapController
                                      .enterAmountIsMoreThanMaxAmount
                                      .value) ...[
                                Expanded(
                                  child: Text(
                                    TextsController().convertDigitsByLocale(
                                      swapController
                                              .enterAmountIsLessThanMinAmount
                                              .value
                                          ? 'swap_min_amount_error'.trParams({
                                              'min_amount': swapController
                                                  .changeAmountValue(minAmount),
                                              'fa_name':
                                                  '${swapController.selectedSourceCurrency.value?.faName}',
                                            })
                                          : 'swap_max_amount_error'.trParams({
                                              'max_amount': swapController
                                                  .changeAmountValue(maxAmount),
                                              'fa_name':
                                                  '${swapController.selectedSourceCurrency.value?.faName}',
                                            }),
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              ] else ...[
                                Expanded(
                                  child: Text(
                                    TextsController().convertDigitsByLocale(
                                      'swap_min_max_value'.trParams({
                                        'min_amount': swapController
                                            .changeAmountValue(minAmount),
                                        'max_amount': swapController
                                            .changeAmountValue(maxAmount),
                                        'fa_name':
                                            '${swapController.selectedSourceCurrency.value?.faName}',
                                      }),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.outline,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
    });
  }
}
