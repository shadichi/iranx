// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/swap/swap_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../res/common/button_style.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/custom_cached_network_image.dart';
import '../common/custom_modal_bottom_sheet.dart';
import '../common/row_column_item_section.dart';
import '../common/snack_bars.dart';
import '../shimmer/base/custom_item_shimmer.dart';
import '/../res/iconsax.dart';
import 'swap_result_modal.dart';

class SwapConfirmationModal extends StatefulWidget {
  const SwapConfirmationModal({super.key});

  @override
  State<SwapConfirmationModal> createState() => _SwapConfirmationModalState();
}

class _SwapConfirmationModalState extends State<SwapConfirmationModal> {
  final SwapController swapController = Get.find(
    tag: AllControllersKey.swapControllerKey,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      swapController.startTimer();
    });
  }

  @override
  void dispose() {
    swapController.timer?.cancel();
    super.dispose();
  }

  Future<void> swapTransfer() async {
    //cancel update timer
    swapController.timer?.cancel();

    bool isSuccess = await swapController.swapTransfer(
      amount: swapController.swapData.value!.sourceAmount,
    );

    if (isSuccess && mounted) {
      AppNavigator.pop();
      swapController.swapHistoryLastOrdersPagingController?.refresh();
      const CustomModalBottomSheet(
        bottomSheetModal: SwapResultModal(),
        bottomSafeArea: false,
      ).openBottomSheet(context: context);
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: swapController.apiMessage,
        type: SnackBarType.fail,
      );
      //start timer if swap transfer is failed
      swapController.startTimer();
    }
  }

  String get swapButtonText {
    return swapController.isButtonUpdating.value
        ? 'updating_price'.tr
        : swapController.isTransferring.value
        ? 'converting'.tr
        : '${'swap'.tr} ( ${TextsController().convertDigitsByLocale(swapController.counter.value.toString())} ${'second'.tr} )';
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return ListView(
      padding: globalMargin * 5,
      shrinkWrap: true,
      children: [
        Column(
          spacing: 5,
          children: [
            Text('swap_confirm'.tr, style: theme.textTheme.titleSmall),
            Divider(color: theme.colorScheme.primaryContainer),
            Row(
              mainAxisAlignment: .spaceBetween,
              spacing: 30,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${'from'.tr}:',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      Row(
                        children: [
                          CustomCachedNetworkImage(
                            imageUrl:
                                swapController
                                    .selectedSourceCurrency
                                    .value
                                    ?.logo ??
                                '',
                            needAuth: false,
                            width: 24,
                            height: 24,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  swapController
                                          .selectedSourceCurrency
                                          .value
                                          ?.faName ??
                                      '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),

                                Text(
                                  '${swapController.selectedSourceCurrency.value?.name} / ${swapController.selectedSourceCurrency.value?.token}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Align(
                        alignment: .center,
                        child: Obx(() {
                          if (swapController.isSwapLoading.value) {
                            return CustomItemShimmer(
                              item: Container(
                                height: 24,
                                width: 100,
                                decoration: BoxDecoration(
                                  borderRadius: globalBorderRadius * 1.5,
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                            );
                          }
                          return Text(
                            TextsController().convertDigitsByLocale(
                              ((swapController.isSourceToDest ?? false)
                                      ? swapController
                                            .swapData
                                            .value!
                                            .sourceAmount
                                      : swapController
                                            .swapData
                                            .value!
                                            .destinationAmount)
                                  .toStringWithMaxPrecision(
                                    maxDigits: SwapController.maxDigitsAfterDot,
                                  ),
                            ),
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                Icon(
                  size: 30,
                  Iconsax.arrow_left_linear,
                  color: theme.colorScheme.outline,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${'to'.tr}:',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      Row(
                        children: [
                          CustomCachedNetworkImage(
                            imageUrl: swapController
                                .selectedDestinationCurrency
                                .value!
                                .logo,

                            needAuth: false,
                            width: 24,
                            height: 24,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  swapController
                                      .selectedDestinationCurrency
                                      .value!
                                      .faName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),

                                Text(
                                  '${swapController.selectedDestinationCurrency.value!.name} / ${swapController.selectedDestinationCurrency.value?.token}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Align(
                        alignment: .center,
                        child: Obx(() {
                          if (swapController.isSwapLoading.value) {
                            return CustomItemShimmer(
                              item: Container(
                                height: 24,
                                width: 100,
                                decoration: BoxDecoration(
                                  borderRadius: globalBorderRadius * 1.5,
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                            );
                          }
                          return Text(
                            TextsController().convertDigitsByLocale(
                              ((swapController.isSourceToDest ?? false)
                                      ? swapController
                                            .swapData
                                            .value!
                                            .destinationAmount
                                      : swapController
                                            .swapData
                                            .value!
                                            .sourceAmount)
                                  .toStringWithMaxPrecision(
                                    maxDigits: SwapController.maxDigitsAfterDot,
                                  ),
                            ),
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Container(
              padding: globalMarginAll * 3,
              decoration: BoxDecoration(
                border: Border.all(
                  width: 1,
                  color: theme.colorScheme.onInverseSurface,
                ),
                borderRadius: globalBorderRadius * 2,
              ),
              child: Column(
                spacing: 15,
                children: [
                  RowColumnItemSection(
                    title: '${'exchange_rate'.tr}:',
                    value: Obx(() {
                      if (swapController.isSwapLoading.value) {
                        return CustomItemShimmer(
                          item: Container(
                            height: 24,
                            width: 120,
                            decoration: BoxDecoration(
                              borderRadius: globalBorderRadius * 1.5,
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                        );
                      }
                      return RichText(
                        textAlign: .start,
                        textDirection: .ltr,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: TextsController().convertDigitsByLocale(
                                '1',
                              ),
                              style: theme.textTheme.labelLarge,
                            ),
                            TextSpan(
                              text:
                                  ' ${swapController.selectedSourceCurrency.value?.token}  =  ',
                              style: theme.textTheme.labelLarge,
                            ),
                            TextSpan(
                              text: TextsController()
                                  .convertDigitsByLocale(
                                    TextsController().removeTrailingZeros(
                                      (swapController
                                                  .selectedDestinationCurrency
                                                  .value
                                                  ?.exchangeRate ??
                                              0)
                                          .toStringAsFixed(
                                            SwapController.maxDigitsAfterDot,
                                          ),
                                    ),
                                  )
                                  .seRagham(),
                              style: theme.textTheme.labelLarge,
                            ),
                            TextSpan(
                              text:
                                  '  ${swapController.selectedDestinationCurrency.value?.token}',
                              style: theme.textTheme.labelLarge,
                            ),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      );
                    }),
                    needDivider: false,
                  ),
                  RowColumnItemSection(
                    title: '${'pay_method'.tr}:',
                    value: Text('wallet'.tr, style: theme.textTheme.labelLarge),
                    needDivider: false,
                  ),
                  RowColumnItemSection(
                    title: '${'wallet_balance'.tr}:',
                    value: RichText(
                      textAlign: .start,
                      textDirection: .ltr,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: TextsController().convertDigitsByLocale(
                              '${swapController.selectedSourceWallet.value?.qty ?? 0}',
                            ),
                            style: theme.textTheme.labelLarge,
                          ),
                          TextSpan(
                            text:
                                '  ${swapController.selectedSourceWallet.value?.symbol}',
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    needDivider: false,
                  ),

                  // add fee if there is any
                  if (swapController.swapInfo?.fee != 0)
                    RowColumnItemSection(
                      title: '${'rate_fee'.tr}:',
                      value: RichText(
                        textAlign: .start,
                        textDirection: .ltr,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: TextsController().convertDigitsByLocale(
                                '${swapController.swapInfo?.fee ?? 0}',
                              ),
                              style: theme.textTheme.labelLarge,
                            ),
                            TextSpan(
                              text:
                                  '  ${swapController.selectedSourceWallet.value?.symbol}',
                              style: theme.textTheme.labelLarge,
                            ),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      needDivider: false,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          swapController.isButtonUpdating.value ||
                              swapController.isTransferring.value
                          ? null
                          : () => swapTransfer(),
                      style: buttonStyle,
                      child: Text(
                        swapButtonText,
                        textDirection: swapController.isTransferring.value
                            ? .ltr
                            : .rtl,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: .center,
          children: [
            Icon(
              Iconsax.info_circle_linear,
              color: theme.colorScheme.outline,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              'price_will_be_updated_every_other_seconds'.trParams({
                'time': TextsController().convertDigitsByLocale(
                  SwapController.defaultTimerInSeconds.toString(),
                ),
              }),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 36),
      ],
    );
  }
}
