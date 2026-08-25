// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' as chattypes;
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/strapi_filter_type.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/custom_error_widget.dart';
import '../../widgets/common/platform_file_preview.dart';
import '../../widgets/common/snack_bars.dart';
import '/../controllers/profile/support_controller.dart';
import '/../controllers/utils/image_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/common/button_style.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import '/../widgets/faq/faq_question_list_section.dart';
import '/../widgets/shimmer/button_shimmer.dart';
import '/../widgets/shimmer/new_ticket_screen_shimmer.dart';
import '/../widgets/support/select_order_modal.dart';
import '/../widgets/support/select_subject_modal.dart';
import '/../widgets/textfield/custom_text_field.dart';

class NewTicketScreen extends StatefulWidget {
  final String? source;

  const NewTicketScreen({super.key, this.source});

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  ImageController imageController = ImageController();

  TextEditingController subjectTicketTextEditingController =
      TextEditingController();
  TextEditingController orderTicketTextEditingController =
      TextEditingController();

  TextEditingController contentTicketTextEditingController =
      TextEditingController();

  int uploadImageLimit = 3;

  bool isImagesUploading = false;
  bool isOrderLoading = false;
  bool isSubmitNewTicketLoading = false;
  bool isDepartmentLoading = false;

  bool isGetOrderFailed = false;
  bool isGetDepartmentFailed = false;

  Future<void> _uploadImages() async {
    bool isSuccess = await imageController.uploadImages(
      supportController.pickedFiles.value,
      requestFields: {'section_type': 'ticket'},
    );

    if (isSuccess) {
      for (var img in imageController.uploadedImageList) {
        final imageMessage = chattypes.Message.image(
          id: supportController.uuid.v4(),
          authorId: supportController.user.id,
          source: img.url,
        );
        supportController.addNewMessage(imageMessage);
      }
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: imageController.apiMessage,
      );
      supportController.pickedFiles.value.clear();
      imageController.uploadedImageList.clear();
    }
  }

  Future<void> _checkFileSize() async {
    setState(() => isImagesUploading = true);

    FilePickerResult? result = await FilePicker.pickFiles(type: FileType.image);

    if (result != null) {
      List<PlatformFile> selectedFiles = result.files;

      // Calculate how many more files can be added
      int remainingSlots =
          uploadImageLimit - supportController.pickedFiles.value.length;

      if (remainingSlots <= 0) {
        showSnackBar(
          title: 'error'.tr,
          message: TextsController().convertDigitsByLocale(
            'max_image_count'.tr,
          ),
          type: SnackBarType.fail,
        );
      } else {
        if (selectedFiles.length > remainingSlots) {
          // Show error if user selected more than allowed
          showSnackBar(
            title: 'error'.tr,
            message: TextsController().convertDigitsByLocale(
              'max_image_count'.tr,
            ),
            type: SnackBarType.fail,
          );
          selectedFiles = selectedFiles.sublist(0, remainingSlots);
        }

        for (var img in selectedFiles) {
          if (img.size > 10485760) {
            showSnackBar(
              title: 'error'.tr,
              message: 'max_size_file_error'.trParams({
                'size': TextsController().convertDigitsByLocale('10'),
              }),
              type: SnackBarType.fail,
            );
            setState(() => isImagesUploading = false);
            return;
          } else {
            setState(() {
              supportController.pickedFiles.value.add(img);
            });
          }
        }
      }
    }

    setState(() => isImagesUploading = false);
  }

  Future<void> _getDepartments() async {
    setState(() {
      isDepartmentLoading = true;
      isGetDepartmentFailed = false;
    });

    bool isSuccess = await supportController.getDepartments();

    if (!isSuccess) {
      showSnackBar(
        title: 'error'.tr,
        message: supportController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isDepartmentLoading = false;
      isGetDepartmentFailed = !isSuccess;
    });
  }

  Future<void> _getOrders() async {
    setState(() {
      isOrderLoading = true;
      isGetOrderFailed = false;
    });
    bool isSuccess = await supportController.getTicketOrders();

    setState(() {
      isOrderLoading = false;
      isGetOrderFailed = !isSuccess;
    });
  }

  Future<void> _submitNewTicket() async {
    if (supportController.selectedSubjectIndex.value != -1 &&
        supportController.newTicketSubject.value != nullString &&
        contentTicketTextEditingController.text.trim().isNotEmpty) {
      setState(() => isSubmitNewTicketLoading = true);

      //If user upload image send to sever
      if (supportController.pickedFiles.value.isNotEmpty) await _uploadImages();

      //add text message from content textfield
      final textMessage = chattypes.Message.text(
        authorId: supportController.user.id,
        createdAt: DateTime.now(),
        id: supportController.uuid.v4(),
        text: supportController.initialMessage,
      );

      //add the message with content to the ticket
      supportController.addNewMessage(textMessage);

      //submit the ticket request
      bool isSuccess = await supportController.submitNewTicket(
        supportController.initialMessage,
        imageController.uploadedImageList,
      );

      if (isSuccess && supportController.ticket != null) {
        //navigate to ticket details screen
        AppNavigator.goNamed(
          routeName: RoutesName.ticketDetailsScreen,
          extra: {'source': widget.source},
          pathParameters: {'ticketId': supportController.ticket!.id},
        );
        supportController.setInitialMessage = '';
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: supportController.apiMessage,
          type: SnackBarType.fail,
        );
        //remove already added message from message list
        await supportController.removeLastMessage();
      }

      //Clear images
      if (supportController.pickedFiles.value.isNotEmpty) {
        supportController.pickedFiles.value.clear();
        imageController.uploadedImageList.clear();
      }

      setState(() => isSubmitNewTicketLoading = false);
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_enter_text_message'.tr,
        type: SnackBarType.fail,
      );
    }
  }

  void _fillSubjectListModal() {
    if (supportController.selectedSubjectIndex.value != -1) {
      setState(() {
        subjectTicketTextEditingController.text =
            supportController.newTicketSubject.value;
        //clear the order textfield
        orderTicketTextEditingController.text = "";
      });
    }
  }

  void _fillOrderListModal() {
    if (supportController.selectedOrderIndex.value != -1) {
      setState(() {
        orderTicketTextEditingController.text = supportController
            .getTicketOrderDisplayText(
              supportController.selectedOrderIndex.value,
            );
      });
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //clear selected images if exists
      supportController.pickedFiles.value.clear();
      //get departments and orders
      await Future.wait([_getDepartments(), _getOrders()]);
    });
    super.initState();
  }

  @override
  void dispose() {
    supportController.selectedSubjectIndex.value = -1;
    supportController.selectedOrderIndex.value = -1;
    supportController.newTicketSubject.value = nullString;
    supportController.setInitialMessage = '';
    supportController.pickedFiles.value.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);
    double height = SizeController().getHeightOfScreen(context);

    return CustomScaffold(
      appBarText: 'new_message_to_support'.tr,
      appBarBottomDivider: true,
      appBarBottomLoading: isSubmitNewTicketLoading,
      bottomSheetLoadingBuilder: (BuildContext context) {
        return const ButtonShimmer();
      },
      bottomSheet: FilledButton(
        onPressed: isImagesUploading || isSubmitNewTicketLoading
            ? null
            : () async => await _submitNewTicket(),
        style: buttonStyle,
        child: Text('create_ticket'.tr),
      ),
      isContentFailed: isGetDepartmentFailed || isGetOrderFailed,
      errorBuilder: (BuildContext context) {
        return CustomErrorWidget(
          onRetry: () async {
            await Future.wait([_getDepartments(), _getOrders()]);
          },
        );
      },
      isContentLoading: isDepartmentLoading,
      loadingBuilder: (BuildContext context) => Container(
        height: height,
        width: width,
        padding: globalMargin * 4,
        child: const NewTicketScreenShimmer(),
      ),
      bodyBuilder: (BuildContext context) => Container(
        height: height,
        width: width,
        padding: globalMargin * 4,
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 33),
            CustomTextField(
              key: const ValueKey('new_ticket_subject'),
              controller: subjectTicketTextEditingController,
              labelText: 'message_subject'.tr,
              parentContext: context,
              readOnly: true,
              keyboardType: TextInputType.none,
              suffixIcon: Icon(
                Iconsax.arrow_down_1_linear,
                color: theme.colorScheme.outline,
                size: 24,
              ),
              onTap: () {
                CustomModalBottomSheet(
                  bottomSheetModal: const SelectSubjectModal(),
                  actionOnCloseModal: (_) => _fillSubjectListModal(),
                ).openBottomSheet(context: context);
              },
            ),
            if (supportController.newTicketSubject.contains('order'.tr)) ...[
              const SizedBox(height: 24),

              if (isOrderLoading) ...[
                SizedBox(
                  height: 56,
                  width: width,
                  child: Column(
                    mainAxisAlignment: .center,
                    children: [
                      Row(
                        children: [
                          const SizedBox(width: 10),
                          Text(
                            'loading_order'.tr,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(width: 10),
                          SpinKitThreeBounce(
                            color: theme.colorScheme.primary,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (isGetOrderFailed) ...[
                SizedBox(
                  height: 56,
                  width: width,
                  child: Row(
                    mainAxisAlignment: .center,
                    children: [
                      MiniCustomErrorWidget(
                        onRetry: () async => _getOrders(),
                        text: 'error_loading_order'.tr,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                CustomTextField(
                  key: const ValueKey('new_ticket_order'),
                  controller: orderTicketTextEditingController,
                  labelText: 'order_number'.tr,
                  parentContext: context,
                  readOnly: true,
                  keyboardType: TextInputType.none,
                  suffixIcon: Icon(
                    Iconsax.arrow_down_1_linear,
                    color: theme.colorScheme.outline,
                    size: 24,
                  ),
                  onTap: () {
                    CustomModalBottomSheet(
                      bottomSheetModal: SelectOrderModal(
                        orderTextEditingController:
                            orderTicketTextEditingController,
                      ),
                      actionOnCloseModal: (_) => _fillOrderListModal(),
                    ).openBottomSheet(context: context);
                  },
                ),
              ],
            ],
            const SizedBox(height: 24),
            CustomTextField(
              key: const ValueKey('new_ticket_content'),
              controller: contentTicketTextEditingController,
              labelText: 'message_content'.tr,
              parentContext: context,
              maxLines: 5,
              minLines: 5,
              textAlignVertical: TextAlignVertical.top,
              onChanged: (value) {
                //fill initial message with content textfield for submit new ticket
                supportController.setInitialMessage = value;
              },
              keyboardType: TextInputType.multiline,
              alignLabelWithHint: true,
            ),
            const SizedBox(height: 33),
            Row(
              mainAxisAlignment: supportController.pickedFiles.value.isNotEmpty
                  ? .spaceBetween
                  : .center,
              children: [
                InkWell(
                  onTap: isImagesUploading
                      ? null
                      : () async {
                          if (supportController.pickedFiles.value.length <
                              uploadImageLimit) {
                            await _checkFileSize();
                          }
                        },
                  borderRadius: globalBorderRadius,
                  child: Container(
                    height: 48,
                    width: 160,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius,
                      border: Border.all(
                        width: 1,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: isImagesUploading
                        ? SpinKitThreeBounce(
                            size: 15,
                            color: theme.colorScheme.primary,
                          )
                        : Row(
                            mainAxisAlignment: .center,
                            children: [
                              Icon(
                                size: 24,
                                color:
                                    supportController.pickedFiles.value.length <
                                        uploadImageLimit
                                    ? theme.colorScheme.outline
                                    : theme.colorScheme.outlineVariant,
                                Iconsax.attach_square_linear,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'attach_file'.tr,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color:
                                      supportController
                                              .pickedFiles
                                              .value
                                              .length <
                                          uploadImageLimit
                                      ? theme.colorScheme.onSurfaceVariant
                                      : theme.colorScheme.outlineVariant,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: supportController.pickedFiles.value.isEmpty ? 0 : 1,
                  child: Directionality(
                    textDirection: TextsController()
                        .getReverseDirectionByLocale(),
                    child: SizedBox(
                      height: 60,
                      child: ListView.builder(
                        itemCount: supportController.pickedFiles.value.length,
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (BuildContext context, int index) {
                          return Padding(
                            padding: EdgeInsets.only(right: globalMargin.right),
                            child: ClipRRect(
                              borderRadius: globalBorderRadius,
                              child: Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  PlatformFilePreview(
                                    file: supportController
                                        .pickedFiles
                                        .value[index],
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                  Padding(
                                    padding: globalMarginAll / 2,
                                    child: InkWell(
                                      borderRadius: globalBorderRadius * 20,
                                      onTap: () {
                                        setState(() {
                                          supportController.pickedFiles.value
                                              .removeAt(index);
                                        });
                                      },
                                      child: Icon(
                                        size: 20,
                                        Iconsax.close_circle_linear,
                                        color: theme.colorScheme.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (supportController.pickedFiles.value.isEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'up_to_three_picture_and_maximum_is_one_mg'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            FaqQuestionListSection(
              key: const ValueKey('faq_question_list_section_ticket'),
              title: Text('faq'.tr, style: theme.textTheme.titleMedium),
              inputs: StrapiRequestInput(
                populate: StrapiFaqFilterType.question.name,
                filters: {
                  StrapiFaqFilterType.faqType: StrapiFaqType.ticket.name,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
