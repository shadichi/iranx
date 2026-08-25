// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../models/route/routes_name.dart';
import '../../common/mini_custom_error_widget.dart';
import '../../common/snack_bars.dart';
import '../../common/tooltip_info_modal.dart';
import '../../shimmer/bank_card_shimmer.dart';
import '../../shimmer/base/custom_item_shimmer.dart';
import '../../wallet/deposit/memo_tag_modal.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/crypto/crypto_man_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/support/full_screen_image_slider_screen.dart';
import '/../widgets/textfield/custom_text_field.dart';

class CryptoManDetailsSection extends StatefulWidget {
  const CryptoManDetailsSection({super.key});

  @override
  State<CryptoManDetailsSection> createState() =>
      _CryptoManDetailsSectionState();
}

class _CryptoManDetailsSectionState extends State<CryptoManDetailsSection> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  CryptoManController cryptoManController = CryptoManController();

  TextEditingController walletAddressController = TextEditingController();
  TextEditingController memoTagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async => await _initCryptoManControllerVariables(),
    );
  }

  Future<void> _initCryptoManControllerVariables() async {
    cryptoManController
      ..resetVariables()
      ..crypto = cryptoCalculatorController.crypto
      ..selectedNetwork = cryptoCalculatorController.selectedNetwork.value;

    customLogger.debug(
      "CryptoManController initialized with: ${cryptoManController.crypto?.name} - ${cryptoManController.selectedNetwork?.name}",
    );

    await _fetchCryptoManWalletDetails();
  }

  Future<void> _fetchCryptoManWalletDetails() async {
    cryptoManController.cryptoManLoading.value = true;

    await cryptoManController.getCryptoManWalletAddress();

    if (cryptoManController.isCryptoManFailed.value) {
      showSnackBar(
        title: 'error'.tr,
        message: cryptoManController.apiMessage,
        type: SnackBarType.fail,
      );
    } else {
      _showMemoTagModal();

      //fill text editing controllers
      walletAddressController.text =
          cryptoManController.cryptoManWalletAddress ?? '';
      memoTagController.text = cryptoManController.cryptoManMemoTag ?? '';
    }

    cryptoManController.cryptoManLoading.value = false;
  }

  void openMemoTagTooltip() {
    CustomModalBottomSheet(
      bottomSheetModal: TooltipInfoModal(
        title: 'memo_tag'.tr,
        description: 'memo_tag_hint'.tr,
      ),
    ).openBottomSheet(context: context);
  }

  void _showMemoTagModal() {
    var theme = Theme.of(context);

    if (cryptoManController.cryptoManMemoTag != null) {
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

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double height = 56;
    double width = SizeController().getWidthOfScreen(context);

    return Obx(
      () => ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 8),
          RichText(
            maxLines: 2,
            text: TextSpan(
              text: "${'wallet_address'.tr} ",
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
              children: [
                TextSpan(
                  text: cryptoCalculatorController.crypto?.symbol,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                TextSpan(
                  text: " ${'your_in_network'.tr} ",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                TextSpan(
                  text:
                      cryptoCalculatorController.selectedNetwork.value?.name ??
                      "",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (cryptoManController.cryptoManLoading.value) ...[
            ...[
              SizedBox(
                height: height,
                width: width,
                child: const CustomItemShimmer(item: BanksCardsShimmer()),
              ),
            ],
          ] else if (cryptoManController.isCryptoManFailed.value) ...[
            SizedBox(
              height: height,
              child: MiniCustomErrorWidget(
                onRetry: () async => await _fetchCryptoManWalletDetails(),
              ),
            ),
          ] else ...[
            if (cryptoManController.cryptoManWalletAddress != null) ...[
              CustomTextField(
                parentContext: context,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                readOnly: true,
                controller: walletAddressController,
                prefixIcon: InkWell(
                  onTap: () {
                    AppNavigator.pushNamed(
                      id: RoutesName.pushNavigatorRoute,
                      page: FullScreenImageSliderScreen(
                        imageUrls: [
                          (
                            cryptoManController.cryptoManWalletAddress ?? '',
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
                      data: cryptoManController.cryptoManWalletAddress ?? '',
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
                    cryptoManController.cryptoManWalletAddress ?? '',
                    context: context,
                  ),
                  icon: Icon(
                    Iconsax.copy_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
            if (cryptoManController.cryptoManMemoTag != null) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Flexible(
                    child: Text(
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
                  IconButton(
                    onPressed: openMemoTagTooltip,
                    icon: const Icon(size: 16, Iconsax.info_circle_linear),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CustomTextField(
                parentContext: context,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                readOnly: true,
                controller: memoTagController,
                suffixIcon: IconButton(
                  onPressed: () => TextsController().copyTextToClipboard(
                    cryptoManController.cryptoManMemoTag ?? '',
                    context: context,
                  ),
                  icon: Icon(
                    Iconsax.copy_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
