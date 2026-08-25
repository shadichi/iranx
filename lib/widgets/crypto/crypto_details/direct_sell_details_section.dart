// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../models/route/routes_name.dart';
import '../../common/custom_modal_bottom_sheet.dart';
import '../../common/mini_custom_error_widget.dart';
import '../../common/snack_bars.dart';
import '../../common/tooltip_info_modal.dart';
import '../../shimmer/bank_card_shimmer.dart';
import '../../shimmer/base/custom_item_shimmer.dart';
import '../../support/full_screen_image_slider_screen.dart';
import '../../textfield/custom_text_field.dart';
import '../../textfield/custom_text_form_field.dart';
import '../../wallet/deposit/memo_tag_modal.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/create_order/deposit_address.dart';
import '/../models/create_order/sell_crypto_operation.dart';
import '/../models/crypto/crypto_network.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class DirectSellDetailsSection extends StatefulWidget {
  const DirectSellDetailsSection({super.key});

  @override
  State<DirectSellDetailsSection> createState() =>
      _DirectSellDetailsSectionState();
}

class _DirectSellDetailsSectionState extends State<DirectSellDetailsSection> {
  bool isDirectSellFailed = false;
  bool isDirectSellLoading = false;

  TextEditingController walletAddressController = TextEditingController();
  TextEditingController memoTagController = TextEditingController();

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async => await _createDirectSellOperation(),
    );
    super.initState();
  }

  void _showMemoTagModal() {
    var theme = Theme.of(context);

    if (cryptoCalculatorController
            .tradeController
            .depositAddressResponse
            ?.memoTag !=
        null) {
      CustomModalBottomSheet(
        enableDrag: false,
        isDismissible: false,
        bottomSheetModal: MemoTagModal(
          cryptoName: cryptoCalculatorController.crypto?.nameFa ?? '',
        ),
        backgroundColor: Color.alphaBlend(
          theme.colorScheme.primary.withValues(alpha: 0.05),
          theme.colorScheme.surface,
        ),
      ).openBottomSheet(context: context);
    }
  }

  void _openMemoTagTooltip() {
    CustomModalBottomSheet(
      bottomSheetModal: TooltipInfoModal(
        title: 'memo_tag'.tr,
        description: 'memo_tag_hint'.tr,
      ),
    ).openBottomSheet(context: context);
  }

  void _openModalTransactionLinkInfo() {
    CustomModalBottomSheet(
      bottomSheetModal: TooltipInfoModal(
        title: 'confirm_transaction_link'.tr,
        description: 'transaction_link_is_phrase_similar_address_info'.tr,
      ),
    ).openBottomSheet(context: context);
  }

  Future<void> _createDirectSellOperation() async {
    setState(() {
      isDirectSellLoading = true;
      isDirectSellFailed = false;
    });

    //Sell crypto operation body data
    SellCryptoOperation bodyData = SellCryptoOperation(
      symbol: cryptoCalculatorController.crypto!.symbol,
      amount: double.tryParse(cryptoCalculatorController.qtyValue) ?? 0.0,
      network: cryptoCalculatorController.calculateSelectedNetwork()!.network,
    );

    bool isSuccess = await cryptoCalculatorController.tradeController
        .createSellCryptoOperation(bodyData);

    if (isSuccess) {
      //request to get deposit address
      await _fetchDepositAddress();
    } else {
      setState(() => isDirectSellFailed = true);

      showSnackBar(
        title: 'error'.tr,
        message: cryptoCalculatorController.tradeController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() => isDirectSellLoading = false);
  }

  Future<void> _fetchDepositAddress() async {
    CryptoNetwork? selectedNetwork = cryptoCalculatorController
        .calculateSelectedNetwork();

    if (selectedNetwork == null) {
      cryptoCalculatorController.isSaveOrderLoading.value = false;
      return;
    }

    //deposit address params for send in url
    DepositAddress params = DepositAddress(
      quantity: cryptoCalculatorController.qtyValue,
      symbol: cryptoCalculatorController.crypto!.symbol,
      network: selectedNetwork.network,
      networkName: selectedNetwork.name,
    );

    bool isSuccess = await cryptoCalculatorController.tradeController
        .getDepositAddress(params);

    if (isSuccess) {
      _showMemoTagModal();

      walletAddressController.text =
          cryptoCalculatorController
              .tradeController
              .depositAddressResponse
              ?.walletAddress ??
          '';

      memoTagController.text =
          cryptoCalculatorController
              .tradeController
              .depositAddressResponse
              ?.memoTag ??
          '';
    } else {
      setState(() => isDirectSellFailed = true);

      showSnackBar(
        title: 'error'.tr,
        message: cryptoCalculatorController.tradeController.apiMessage,
        type: SnackBarType.fail,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    double height = 56;
    double width = SizeController().getWidthOfScreen(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${'wallet_address'.tr} ${'iran_exchange'.tr}',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        if (isDirectSellLoading) ...[
          SizedBox(
            height: height,
            width: width,
            child: const CustomItemShimmer(item: BanksCardsShimmer()),
          ),
        ] else ...[
          if (isDirectSellFailed) ...[
            SizedBox(
              height: height,
              child: MiniCustomErrorWidget(
                onRetry: () async => await _createDirectSellOperation(),
              ),
            ),
          ] else ...[
            if (cryptoCalculatorController
                    .tradeController
                    .depositAddressResponse
                    ?.walletAddress !=
                null) ...[
              CustomTextField(
                parentContext: context,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                readOnly: true,
                controller: walletAddressController,
                prefixIcon: InkWell(
                  onTap: () {
                    AppNavigator.push(
                      id: RoutesName.fullImageSliderScreen,
                      page: FullScreenImageSliderScreen(
                        imageUrls: [
                          (
                            cryptoCalculatorController
                                    .tradeController
                                    .depositAddressResponse
                                    ?.walletAddress ??
                                '',
                            true,
                          ),
                        ],
                        currentActiveIndex: 0,
                      ),
                    );
                  },
                  child: Container(
                    width: 57,
                    height: 57,
                    padding: globalMarginAll,
                    child: QrImageView(
                      data:
                          cryptoCalculatorController
                              .tradeController
                              .depositAddressResponse
                              ?.walletAddress ??
                          '',
                      version: QrVersions.auto,
                      dataModuleStyle: QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: theme.colorScheme.onSurface,
                      ),
                      eyeStyle: QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                suffixIcon: IconButton(
                  onPressed: () => TextsController().copyTextToClipboard(
                    cryptoCalculatorController
                            .tradeController
                            .depositAddressResponse
                            ?.walletAddress ??
                        '',
                    context: context,
                  ),
                  icon: Icon(
                    Iconsax.copy_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
            if (cryptoCalculatorController
                    .tradeController
                    .depositAddressResponse
                    ?.memoTag !=
                null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Flexible(
                    child: Obx(
                      () => Text(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        'tag_or_memo_in_network'.trParams({
                          'network':
                              cryptoCalculatorController
                                  .selectedNetwork
                                  .value
                                  ?.name ??
                              "",
                        }),
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _openMemoTagTooltip,
                    icon: const Icon(size: 16, Iconsax.info_circle_linear),
                  ),
                ],
              ),
              CustomTextField(
                parentContext: context,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                readOnly: true,
                controller: memoTagController,
                suffixIcon: IconButton(
                  onPressed: () => TextsController().copyTextToClipboard(
                    cryptoCalculatorController
                            .tradeController
                            .depositAddressResponse
                            ?.memoTag ??
                        '',
                    context: context,
                  ),
                  icon: Icon(
                    Iconsax.copy_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
            Row(
              children: [
                Text(
                  'confirm_transaction_link'.tr,
                  style: theme.textTheme.labelLarge,
                ),
                IconButton(
                  onPressed: _openModalTransactionLinkInfo,
                  icon: const Icon(size: 16, Iconsax.info_circle_linear),
                ),
              ],
            ),
            CustomTextFormField(
              parentContext: context,
              labelText: 'confirm_transaction_link'.tr,
              controller: cryptoCalculatorController
                  .transactionListTextEditingController,
            ),
          ],
        ],
      ],
    );
  }
}
