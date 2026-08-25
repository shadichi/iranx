// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/swap/swap_controller.dart';
import '../../controllers/utils/size_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../../res/assets.dart';
import '../../res/common/button_style.dart';
import '../../res/common/universal_converter.dart';
import '../../res/enum/swap_currency_type.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/custom_cached_network_image.dart';
import '../common/custom_error_widget.dart';
import '../common/custom_modal_bottom_sheet.dart';
import '../common/custom_no_item_section.dart';
import '../common/mini_custom_error_widget.dart';
import '../common/spin_kit_three_bounce.dart';
import '../crypto/crypto_details/does_not_have_enough_wallet_balance_modal.dart';
import '../shimmer/base/custom_item_shimmer.dart';
import '../shimmer/discount_crypto_calculator_shimmer.dart';
import '../textfield/custom_text_field.dart';
import '../wallet/all_stock_section.dart';
import 'swap_confirmation_modal.dart';
import 'swap_currencies_modal.dart';
import 'swap_min_max_section.dart';

class SwapCalculatorSection extends StatefulWidget {
  const SwapCalculatorSection({super.key});

  @override
  State<SwapCalculatorSection> createState() => _SwapCalculatorSectionState();
}

class _SwapCalculatorSectionState extends State<SwapCalculatorSection> {
  bool isSourceFailed = false;
  bool isSourceLoading = false;

  bool isDestinationLoading = false;

  bool isWalletFailed = false;
  bool isWalletLoading = false;

  bool isSwapInfoLoading = true;

  SwapController swapController = Get.find<SwapController>(
    tag: AllControllersKey.swapControllerKey,
  );

  // Fetch needed data for this section
  // This includes swap currencies and wallet details
  Future<void> _fetchNeededData() async {
    await _getSwapInfo();

    if (swapController.swapInfo?.isActive ?? false) {
      await _getSwapSourceCurrencies();
      await _getWalletDetails();
    }
  }

  Future<void> _getSwapInfo() async {
    setState(() => isSwapInfoLoading = true);
    await swapController.getSwapInfo();
    setState(() => isSwapInfoLoading = false);
  }

  Future<void> _getSwapSourceCurrencies() async {
    setState(() {
      isSourceLoading = true;
      isSourceFailed = false;
    });

    await swapController.getSwapSourceCurrencies();

    if (swapController.sourceCurrencies.isEmpty) {
      setState(() => isSourceFailed = true);
    } else {
      // Handle default currency selection
      swapController.selectedSourceCurrency.value =
          swapController.sourceCurrencies.firstWhereOrNull(
            (item) => item.token == swapController.defaultSourceCurrency,
          ) ??
          swapController.sourceCurrencies.first;

      // get destination with default symbol
      _getSwapDestCurrencies();
    }

    setState(() => isSourceLoading = false);
  }

  Future<void> _getSwapDestCurrencies() async {
    setState(() => isDestinationLoading = true);

    await swapController.getSwapDestinationCurrency();

    if (swapController.destinationCurrencies.isNotEmpty) {
      // Handle default destination currency selection
      swapController.selectedDestinationCurrency.value =
          swapController.destinationCurrencies.first;
    }

    setState(() => isDestinationLoading = false);
  }

  Future<void> _getWalletDetails() async {
    setState(() {
      isWalletLoading = true;
      isWalletFailed = false;
    });

    bool isSuccess = await swapController.walletController.getWalletDetails();

    if (isSuccess) {
      // Set selected source wallet based on default currency token
      swapController.findSelectedSourceWallet(
        swapController.defaultSourceCurrency,
      );
    } else {
      setState(() => isWalletFailed = true);
    }

    setState(() => isWalletLoading = false);
  }

  // Open currency modal base on type
  void openCurrencyModal(SwapCurrencyType type) {
    CustomModalBottomSheet(
      bottomSheetModal: SwapCurrenciesModal(type: type),
      actionOnCloseModal: (value) async {
        if (value == null) return;

        switch (type) {
          case SwapCurrencyType.source:
            swapController.handleSelectedSourceCurrency(value);

            // Refresh destination list based on new source
            await _getSwapDestCurrencies();
            break;
          case SwapCurrencyType.destination:
            swapController.handleSelectedDestinationCurrency(value);
            break;
        }

        // Update ui
        setState(() {
          swapController.sourceAmountController.text = '';
          swapController.destinationAmountController.text = '';
        });
      },
    ).openBottomSheet(context: context);
  }

  @override
  initState() {
    swapController.resetVariables();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchNeededData();
    });
    super.initState();
  }

  bool get isSwapButtonActive {
    return swapController.isSwapLoading.value ||
        swapController.swapData.value == null ||
        swapController.isReversingCurrencies.value ||
        swapController.sourceAmountController.text.isEmpty ||
        swapController.destinationAmountController.text.isEmpty ||
        swapController.enterAmountIsLessThanMinAmount.value ||
        swapController.enterAmountIsMoreThanMaxAmount.value ||
        swapController.swapData.value!.destinationAmount < 0;
  }

  bool get isUserCurrentWalletBalanceIsLessThanEnteredAmount {
    String sourceAmountText = swapController.sourceAmountController.text
        .removeSeRagham()
        .toEnglishDigit();
    num sourceAmount = DynamicConverter.toNumValue(sourceAmountText);

    num userBalance = DynamicConverter.toNumValue(
      swapController.selectedSourceWallet.value?.qty,
    );

    return sourceAmount > userBalance;
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return Column(
      children: [
        if (isSwapInfoLoading || isSourceLoading) ...[
          // Loading state
          const DiscountCryptoCalculatorShimmer(),
        ] else if (swapController.swapInfo?.isActive == false) ...[
          // Not Active state
          CustomNoItemSection(
            svg: Get.find<AssetsController>(
              tag: AllControllersKey.assetsControllerKey,
            ).getAsset(Assets.of(context).images.svgs.not_found_svg),
            text: 'this_service_not_available'.tr,
          ),
        ] else if (isSourceFailed) ...[
          // Error state
          CustomErrorWidget(
            onRetry: _fetchNeededData,
            ignoreHeightParameter: false,
            height: 321,
          ),
        ] else ...[
          // Normal state
          SizedBox(
            width: width,
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: globalBorderRadius * 2,
              ),
              color: theme.colorScheme.surfaceContainerLowest,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: .center,
                    children: [
                      Text(
                        'swap_title'.tr,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 24, color: theme.colorScheme.primary),
                  sourceSection,
                  Obx(
                    () => Center(
                      child:
                          (swapController.isSwapLoading.value ||
                              swapController.isReversingCurrencies.value)
                          ? SizedBox(
                              height: 32,
                              child: SpinKitThreeBounce(
                                size: 13,
                                color: theme.colorScheme.primary,
                              ),
                            )
                          : (swapController
                                    .selectedDestinationCurrency
                                    .value
                                    ?.hasReversePair ??
                                false)
                          ? InkWell(
                              onTap: () => swapController.reverseCurrencies(),
                              borderRadius: globalBorderRadius * 10,
                              child: Icon(
                                size: 32,
                                Iconsax.arrange_circle_linear,
                                color: theme.colorScheme.outline,
                              ),
                            )
                          : Icon(
                              size: 32,
                              Iconsax.arrow_circle_down_linear,
                              color: theme.colorScheme.outline,
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  destinationSection,

                  if (swapController.selectedDestinationCurrency.value != null)
                    rateSection,
                  const SizedBox(height: 12),
                  SizedBox(
                    width: width,
                    child: Padding(
                      padding: globalMargin * 4,
                      child: Obx(
                        () => FilledButton(
                          style: buttonStyle,
                          onPressed: isSwapButtonActive
                              ? null
                              : isUserCurrentWalletBalanceIsLessThanEnteredAmount
                              ? () {
                                  CustomModalBottomSheet(
                                    bottomSheetModal:
                                        DoesNotHaveEnoughWalletBalanceModal(
                                          cryptoName: swapController
                                              .selectedSourceWallet
                                              .value
                                              ?.symbol,

                                          description:
                                              'do_not_have_enough_balance_for_swap'
                                                  .trParams({
                                                    'crypto':
                                                        swapController
                                                            .selectedSourceWallet
                                                            .value
                                                            ?.symbol ??
                                                        '',
                                                  }),
                                        ),
                                    bottomSafeArea: false,
                                  ).openBottomSheet(context: context);
                                }
                              : () {
                                  const CustomModalBottomSheet(
                                    bottomSheetModal: SwapConfirmationModal(),
                                    bottomSafeArea: false,
                                  ).openBottomSheet(context: context);
                                },
                          child: Text('swap'.tr),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget get sourceSection {
    ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: .start,
      children: [
        Obx(
          () => Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              const SizedBox(width: 16),
              Text('${'from'.tr}:', style: theme.textTheme.labelMedium),
              Expanded(
                child: Row(
                  mainAxisAlignment: .end,
                  children: [
                    if (isWalletFailed) ...[
                      MiniCustomErrorWidget(
                        height: 20,
                        iconSize: 15,
                        text: 'error'.tr,
                        padding: EdgeInsets.zero,
                        onRetry: _getWalletDetails,
                      ),
                    ] else ...[
                      Text(
                        '${'available_balance'.tr}:  ',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      if (swapController.isReversingCurrencies.value ||
                          isWalletLoading) ...[
                        SpinKitThreeBounce(
                          size: 10,
                          color: theme.colorScheme.primary,
                        ),
                      ] else ...[
                        Flexible(
                          child: RichText(
                            textAlign: .end,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: TextsController()
                                      .convertDigitsByLocale(
                                        swapController
                                                .selectedSourceWallet
                                                .value
                                                ?.qty ??
                                            '0',
                                      )
                                      .seRagham(),

                                  style: theme.textTheme.labelMedium,
                                ),
                                TextSpan(
                                  text:
                                      ' ${swapController.selectedSourceWallet.value?.symbol}',
                                  style: theme.textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  AppNavigator.goNamed(
                    routeName: RoutesName.walletTransactionScreen,
                    queryParameters: {
                      'symbol':
                          swapController.selectedSourceWallet.value?.symbol,
                    },
                    extra: {'source': AppNavigator.getCurrentUrl()},
                  );
                },
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Iconsax.add_circle_linear,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.secondaryContainer),
            borderRadius: globalBorderRadius * 1.5,
          ),
          margin: globalMargin * 4,
          child: Row(
            mainAxisAlignment: .center,
            crossAxisAlignment: .center,
            children: [
              InkWell(
                onTap: () {
                  // Open source modal
                  openCurrencyModal(SwapCurrencyType.source);
                },
                borderRadius: globalBorderRadius,
                child: Obx(
                  () => Row(
                    children: [
                      const SizedBox(width: 12),
                      CustomCachedNetworkImage(
                        width: 25,
                        height: 25,
                        imageUrl:
                            swapController.selectedSourceCurrency.value?.logo ??
                            '',
                      ),
                      const SizedBox(width: 6),
                      Row(
                        children: [
                          const SizedBox(width: 6),
                          Text(
                            swapController
                                    .selectedSourceCurrency
                                    .value
                                    ?.faName ??
                                swapController
                                    .selectedSourceCurrency
                                    .value
                                    ?.name ??
                                '',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(width: 8),
                          const Icon(Iconsax.arrow_down_1_linear, size: 12),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Obx(
                    () => CustomTextField(
                      parentContext: context,
                      controller: swapController.sourceAmountController,
                      textDirection: TextsController()
                          .getReverseDirectionByLocale(),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        hintText:
                            swapController.selectedSourceCurrency.value == null
                            ? ''
                            : swapController.isSwapLoading.value
                            ? 'converting'.tr
                            : 'amount_to'.trParams({
                                'currency':
                                    swapController
                                        .selectedSourceCurrency
                                        .value
                                        ?.name ??
                                    '',
                              }),
                        hintTextDirection: TextDirection.ltr,
                        hintStyle: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.outlineVariant,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      onChanged: (value) {
                        swapController.setSourceControllerText(value);
                      },
                      enabled: !swapController.isSwapLoading.value,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            const SwapMinMaxSection(),
            Obx(
              () => Container(
                height: 48,
                padding: globalMargin * 4,
                child: swapController.isReversingCurrencies.value
                    ? null
                    : AllStockSection(
                        padding: EdgeInsets.zero,
                        balance: DynamicConverter.toNumValue(
                          swapController.selectedSourceWallet.value?.qty,
                        ),
                        onStockTap: () {
                          String stockValue =
                              swapController.selectedSourceWallet.value?.qty ??
                              '';

                          num maxSourceAmount = swapController
                              .getSourceMinMaxAmount()
                              .$2;

                          // set stock value to max source amount if user balance is more than max source amount
                          if (DynamicConverter.toNumValue(stockValue) >
                              maxSourceAmount) {
                            stockValue = maxSourceAmount.toString();
                          }

                          // Fill amount with the crypto wallet balance of the user
                          swapController.sourceAmountController.text =
                              TextsController().convertDigitsByLocale(
                                stockValue,
                              );

                          // Calculate stock from source
                          swapController.setSourceControllerText(stockValue);
                        },
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget get destinationSection {
    ThemeData theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text('${'to'.tr}:', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.secondaryContainer),
              borderRadius: globalBorderRadius * 1.5,
            ),
            child: Obx(
              () => Row(
                mainAxisAlignment: .center,
                crossAxisAlignment: .center,
                children: [
                  const SizedBox(width: 12),
                  if (swapController.isReversingCurrencies.value ||
                      isDestinationLoading) ...[
                    CustomItemShimmer(
                      item: Row(
                        children: [
                          Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 40,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius: globalBorderRadius * 1.5,
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Iconsax.arrow_down_1_linear, size: 12),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ),
                  ] else ...[
                    Obx(
                      () => Row(
                        children: [
                          CustomCachedNetworkImage(
                            width: 25,
                            height: 25,
                            imageUrl:
                                swapController
                                    .selectedDestinationCurrency
                                    .value
                                    ?.logo ??
                                '',
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap:
                                isDestinationLoading ||
                                    swapController
                                            .selectedDestinationCurrency
                                            .value ==
                                        null
                                ? null
                                : () {
                                    // Open source modal
                                    openCurrencyModal(
                                      SwapCurrencyType.destination,
                                    );
                                  },
                            borderRadius: globalBorderRadius,
                            child: Row(
                              children: [
                                const SizedBox(width: 6),
                                Text(
                                  swapController
                                          .selectedDestinationCurrency
                                          .value
                                          ?.faName ??
                                      swapController
                                          .selectedDestinationCurrency
                                          .value
                                          ?.name ??
                                      '-',
                                  style: theme.textTheme.labelMedium,
                                ),

                                const SizedBox(width: 8),
                                const Icon(
                                  Iconsax.arrow_down_1_linear,
                                  size: 12,
                                ),
                                const SizedBox(width: 6),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  Expanded(
                    child: Obx(
                      () => CustomTextField(
                        parentContext: context,
                        controller: swapController.destinationAmountController,
                        textDirection: TextsController()
                            .getReverseDirectionByLocale(),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          hintText:
                              swapController
                                      .selectedDestinationCurrency
                                      .value ==
                                  null
                              ? ''
                              : swapController.isSwapLoading.value
                              ? 'converting'.tr
                              : 'amount_to'.trParams({
                                  'currency':
                                      swapController
                                          .selectedDestinationCurrency
                                          .value
                                          ?.name ??
                                      '',
                                }),
                          hintTextDirection: TextDirection.ltr,
                          hintStyle: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.outlineVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        onChanged: (value) {
                          swapController.setDestinationControllerText(value);
                        },
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        enabled: !swapController.isSwapLoading.value,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget get rateSection {
    ThemeData theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: globalMargin * 5,
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                '${'exchange_rate'.tr}: ',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              Obx(() {
                if (swapController.isReversingCurrencies.value) {
                  return CustomItemShimmer(
                    item: Container(
                      height: 16,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                  );
                } else {
                  return Expanded(
                    child: RichText(
                      textAlign: .start,
                      textDirection: .ltr,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: TextsController().convertDigitsByLocale('1'),
                            style: theme.textTheme.labelSmall,
                          ),
                          TextSpan(
                            text:
                                ' ${swapController.selectedSourceCurrency.value?.token}  =  ',
                            style: theme.textTheme.labelSmall,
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
                                        .toStringAsFixed(5),
                                  ),
                                )
                                .seRagham(),
                            style: theme.textTheme.labelSmall,
                          ),
                          TextSpan(
                            text:
                                '  ${swapController.selectedDestinationCurrency.value?.token}',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }),
            ],
          ),
        ),
      ],
    );
  }
}
