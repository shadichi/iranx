// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../../controllers/routes/app_navigator.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/image_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/uploaded_image.dart';
import '/../models/wallet/deposit_without_id.dart';
import '/../res/common/button_style.dart';
import '/../res/common/universal_converter.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/row_column_item_section.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/common/upload_image_section.dart';
import '/../widgets/textfield/custom_text_field.dart';
import '/../widgets/wallet/deposit/deposit_box_section.dart';
import '/../widgets/wallet/deposit/deposit_with_id_warning_section.dart';

class DepositWithoutIdScreen extends StatefulWidget {
  final String? depositAmount;

  const DepositWithoutIdScreen({super.key, this.depositAmount});

  @override
  State<DepositWithoutIdScreen> createState() => _DepositWithoutIdScreenState();
}

class _DepositWithoutIdScreenState extends State<DepositWithoutIdScreen> {
  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  ImageController imageController = ImageController();

  TextEditingController depositAmountTextController = TextEditingController();

  bool isLoading = false;

  int selectedAmount = 0;
  bool isInitValidator = true;

  void _clearUploadImage() {
    imageController.uploadedImageList.clear();
  }

  String? depositAmountValidator(String? value) {
    if (isInitValidator) return null;

    if (value == null || value.trim().isEmpty) {
      return 'please_insert_amount'.tr;
    } else {
      return null;
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      walletController.traceIdController.clear();
      walletController.traceIdController.add(TextEditingController());
      _fillDepositAmount();
    });
    super.initState();
  }

  void _fillDepositAmount() {
    if (widget.depositAmount != null) {
      setState(() {
        depositAmountTextController.text = TextsController()
            .convertDigitsByLocale(widget.depositAmount!.toToman().seRagham());
      });
    }
  }

  void _addImageWidget() {
    setState(() {
      walletController.traceIdController.add(TextEditingController());
    });
  }

  void _removeImageWidget(int index) {
    walletController.traceIdController.removeAt(index);

    if (imageController.uploadedImageList.isNotEmpty &&
        index < imageController.uploadedImageList.length) {
      imageController.uploadedImageList.removeAt(index);
    }
  }

  Future<void> _sendDocument() async {
    //Join all the trace code together
    String joinedTraceCode = walletController.traceIdController
        .map((controller) => controller.text)
        .join(',');

    //Calculate trace code count
    int traceCodeCount = joinedTraceCode
        .split(',')
        .where((item) => item.trim().isNotEmpty)
        .length;

    //Create media id list
    List<String> mediaIds = imageController.uploadedImageList
        .map((image) => image.id)
        .toList();

    if (traceCodeCount != walletController.traceIdController.length ||
        traceCodeCount != imageController.uploadedImageList.length ||
        depositAmountTextController.text.isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'fill_all_added_deposit_proof'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    DepositWithoutId depositData = DepositWithoutId(
      mediaId: mediaIds,
      traceId: joinedTraceCode,
      amount: DynamicConverter.toNumValue(
        depositAmountTextController.text.removeSeRagham().toEnglishDigit(),
      ),
    );

    bool isSuccess = await walletController.chargeWithoutId(
      bodyData: depositData,
    );
    if (isSuccess) {
      //clear images from image controller
      _clearUploadImage();

      showSnackBar(
        title: 'success'.tr,
        message: 'mission_accomplished'.tr,
        type: SnackBarType.success,
      );

      AppNavigator.goNamed(routeName: RoutesName.walletScreen);
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: walletController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _clearUploadImage();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarCenterTitle: true,
      appBarBottomDivider: true,
      appBarBottomLoading: isLoading,
      appBarText: 'charge_without_id'.tr,
      bodyBuilder: (BuildContext context) => ListView(
        shrinkWrap: true,
        padding: globalMargin * 4,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 24),
          //use this if description not empty
          HtmlWidget(walletController.depositInfo?.description ?? ""),
          const DepositWithIdWarningSection(),
          const SizedBox(height: 16),
          DepositBoxSection(
            title: 'destination_account_information'.tr,
            values: [
              const SizedBox(height: 16),
              RowColumnItemSection(
                title: 'name_of_the_account_holder'.tr,
                value: Text(
                  'paliz_inc'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              RowColumnItemSection(
                title: 'sheba_number'.tr,
                value: Text(
                  TextsController().convertDigitsByLocale(
                    walletController.depositInfo?.shebaNo ?? "",
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                needCopy: true,
                contentToCopy: walletController.depositInfo?.shebaNo ?? "",
              ),
              const SizedBox(height: 16),
              RowColumnItemSection(
                title: 'card_number'.tr,
                value: Text(
                  TextsController().convertDigitsByLocale(
                    walletController.depositInfo?.cardNo ?? "",
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                needCopy: true,
                contentToCopy:
                    walletController.depositInfo?.cardNo?.replaceAll('-', '') ??
                    "",
              ),
              const SizedBox(height: 16),
              RowColumnItemSection(
                title: 'account_number'.tr,
                value: Text(
                  TextsController().convertDigitsByLocale(
                    walletController.depositInfo?.accountNo ?? "",
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                needCopy: true,
                contentToCopy:
                    walletController.depositInfo?.accountNo?.replaceAll(
                      '-',
                      '',
                    ) ??
                    "",
              ),
            ],
          ),
          const SizedBox(height: 24),
          CustomTextField(
            controller: depositAmountTextController,
            labelText: 'total_deposit_amount'.tr,
            parentContext: context,
            suffixIconConstraints: const BoxConstraints(minWidth: 35),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'toman'.tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
            errorText: depositAmountValidator(depositAmountTextController.text),
            keyboardType: TextInputType.number,
            needSeRagham: true,
            needFormatTextFieldNumber: true,
            onChanged: (String value) {
              isInitValidator = false;

              //If value not empty fill selected amount
              selectedAmount = value.trim().isEmpty
                  ? 0
                  : DynamicConverter.toNumValue(
                      value.removeSeRagham().toEnglishDigit(),
                    ).toInt();

              // Update Ui
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          Text(
            'upload_deposit_receipt'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: walletController.traceIdController.length,
              itemBuilder: (BuildContext context, int index) {
                return Column(
                  children: [
                    UploadImageSection(
                      key: ValueKey(walletController.traceIdController[index]),
                      // Use a unique key based on the trace ID
                      allowMultiple: false,
                      maxUploadSize: 5242880,
                      traceCode: walletController.traceIdController[index],
                      payload: const {
                        'automatic': '0',
                        'access_type': 'private',
                        'section_type': 'user-document',
                      },
                      index: index,
                      onSuccessUploadImage:
                          (UploadedImage uploadedUrl, PlatformFile? imageFile) {
                            setState(() {
                              imageController.uploadedImageList.add(
                                uploadedUrl,
                              );
                            });
                          },
                      onRemoveImage: (file) {
                        setState(() {
                          imageController.uploadedImageList.removeWhere(
                            (image) => image.id == file.id,
                          );
                        });
                      },
                      onRemoveSection: () {
                        _removeImageWidget(index);
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
          FilledButton.icon(
            style: buttonStyle.copyWith(
              backgroundColor: WidgetStateProperty.all(
                theme.colorScheme.onInverseSurface,
              ),
            ),
            onPressed: () => _addImageWidget(),
            icon: Icon(Icons.add, size: 18, color: theme.colorScheme.outline),
            label: Text(
              'add_new_image'.tr,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
      bottomSheet: FilledButton(
        onPressed: isLoading ? null : () async => await _sendDocument(),
        style: buttonStyle,
        child: Text('send_documents'.tr),
      ),
    );
  }
}
