// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/text_controller.dart';
import '../../models/route/routes_name.dart';
import '../../models/uploaded_image.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/iconsax.dart';
import '../support/full_screen_image_slider_screen.dart';
import '../textfield/custom_text_field.dart';
import '/../controllers/utils/image_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import 'custom_cached_network_image.dart';
import 'snack_bars.dart';

class UploadImageSection extends StatefulWidget {
  final bool isEditable;
  final int maxUploadSize;
  final bool allowMultiple;
  final Map<String, String> payload;
  final ImageController? imageController;
  final TextEditingController? traceCode;

  final int? index;
  final VoidCallback? onRemoveSection;

  final Function(UploadedImage)? onRemoveImage;
  final Function(UploadedImage, PlatformFile? file)? onSuccessUploadImage;

  const UploadImageSection({
    super.key,
    this.traceCode,
    this.onRemoveImage,
    this.onSuccessUploadImage,
    required this.payload,
    this.isEditable = true,
    required this.allowMultiple,
    required this.maxUploadSize,
    this.imageController,
    this.index,
    this.onRemoveSection,
  });

  @override
  State<UploadImageSection> createState() => _UploadImageSectionState();
}

class _UploadImageSectionState extends State<UploadImageSection> {
  ImageController? imageController;

  bool isImageUploading = false;

  PlatformFile? imageFile;
  String? uploadedImageUrl;
  String? uploadedImageId;

  //clear list of images from controller and ui
  void _removeImageAndResetWidget({
    bool isDispose = false,
    bool callSetState = true,
  }) {
    if (widget.onRemoveImage != null && !isDispose) {
      widget.onRemoveImage!(
        UploadedImage(
          id: imageController!.uploadedImageList.first.id,
          url: imageController!.uploadedImageList.first.url,
        ),
      );
    }

    imageController?.uploadedImageList.clear();

    uploadedImageId = null;
    uploadedImageUrl = null;

    //If we want to use this function in dispose should pass `FALSE` to this function
    if (callSetState) {
      setState(() {});
    }
  }

  void _pickAndUploadImage() async {
    if (!isImageUploading) {
      final PlatformFile? pickedFile = widget.allowMultiple
          ? (await FilePicker.pickFiles(
              type: FileType.image,
            ))?.files.firstOrNull
          : await FilePicker.pickFile(type: FileType.image);

      if (pickedFile != null) {
        setState(() {
          imageFile = pickedFile;
        });

        if (imageFile!.size > widget.maxUploadSize) {
          showSnackBar(
            title: 'error'.tr,
            message: 'max_size_file_error'.trParams({
              'size': widget.maxUploadSize.toString()[0],
            }),
            type: SnackBarType.fail,
          );
          return;
        }

        //upload image
        setState(() {
          isImageUploading = true;
        });

        bool isImageUploaded = await imageController!.uploadImages([
          imageFile!,
        ], requestFields: widget.payload);
        if (isImageUploaded) {
          if (imageController!.uploadedImageList.isNotEmpty) {
            uploadedImageUrl = imageController?.uploadedImageList.first.url;
            uploadedImageId = imageController?.uploadedImageList.first.id;

            //if upload image has custom onTap function
            if (widget.onSuccessUploadImage != null) {
              widget.onSuccessUploadImage!(
                UploadedImage(
                  id: imageController!.uploadedImageList.first.id,
                  url: imageController!.uploadedImageList.first.url,
                ),
                imageFile,
              );
            }
          }
        } else {
          showSnackBar(
            title: 'error'.tr,
            message: imageController?.apiMessage ?? "",
            type: SnackBarType.fail,
          );
        }
        setState(() {
          isImageUploading = false;
        });
      } else {
        setState(() {
          imageFile = null;
        });
      }
    }
  }

  String? _traceIdValidator() {
    // the trace id was null but the file was uploaded
    if (widget.traceCode!.text.isEmpty && uploadedImageUrl != null) {
      return 'trace_id_not_empty'.tr;
    }
    return null;
  }

  String? _uploadedImageValidator() {
    if (imageController!.uploadedImageList.isNotEmpty) {
      setState(() {
        uploadedImageUrl = imageController?.uploadedImageList.first.url;
      });
    }

    // the trace id was filled but the file was not uploaded
    if (widget.traceCode != null) {
      if (widget.traceCode!.text.isNotEmpty && uploadedImageUrl == null) {
        return 'choose_image_desc'.tr;
      }
    } else {
      if (uploadedImageUrl == null) {
        return 'choose_image_desc'.tr;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _removeImageAndResetWidget(isDispose: true, callSetState: false);
    super.dispose();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //fill or make a new imageController
      if (widget.imageController == null) {
        setState(() {
          imageController = ImageController();
        });
      } else {
        setState(() {
          imageController = widget.imageController;
        });
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: globalBorderRadius * 2,
      ),
      padding: globalMargin * 3,
      child: imageController != null
          ? ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 22),
                if (widget.onRemoveSection != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        TextsController().convertDigitsByLocale(
                          ' ${'proof_of_deposit'.tr} ${(widget.index ?? 0) > 0 ? (widget.index ?? 0) + 1 : ''}',
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (widget.index != 0)
                        InkWell(
                          borderRadius: globalBorderRadius * 10,
                          onTap: widget.onRemoveSection,
                          child: Icon(
                            Iconsax.trash_linear,
                            color: theme.colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                ],
                Column(
                  children: [
                    if (widget.traceCode != null) ...[
                      CustomTextField(
                        labelText: 'enter_trace_code'.tr,
                        parentContext: context,
                        controller: widget.traceCode,
                        keyboardType: TextInputType.number,
                        scrollPadding: EdgeInsets.only(
                          bottom:
                              MediaQuery.of(context).viewInsets.bottom + 300,
                        ),
                        errorText: _traceIdValidator(),
                        needFormatTextFieldNumber: true,
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (isImageUploading) ...[
                      SizedBox(
                        height: 160,
                        width: width,
                        child: SpinKitThreeBounce(
                          size: 13,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ] else ...[
                      if (imageController!.uploadedImageList.isNotEmpty) ...[
                        Stack(
                          children: [
                            InkWell(
                              onTap: () {
                                if (imageController!
                                    .uploadedImageList
                                    .first
                                    .url
                                    .isNotEmpty) {
                                  //open image in full screen image
                                  AppNavigator.push(
                                    id: RoutesName.fullImageSliderScreen,
                                    page: FullScreenImageSliderScreen(
                                      imageUrls: [
                                        (
                                          imageController!
                                              .uploadedImageList
                                              .first
                                              .url,
                                          false,
                                        ),
                                      ],
                                      currentActiveIndex: 0,
                                    ),
                                    withTransition: true,
                                  );
                                }
                              },
                              child: ClipRRect(
                                borderRadius: globalBorderRadius,
                                child: CustomCachedNetworkImage(
                                  needAuth: true,
                                  imageUrl: imageController!
                                      .uploadedImageList
                                      .first
                                      .url,
                                  width: width,
                                  height: 160,
                                  fit: BoxFit.fitWidth,
                                ),
                              ),
                            ),
                            // the first item should not have delete button
                            if (imageController!.uploadedImageList.isNotEmpty &&
                                widget.isEditable)
                              Positioned(
                                top: -5,
                                left: -5,
                                child: IconButton(
                                  onPressed: () {
                                    //remove image and reset the widget
                                    _removeImageAndResetWidget();
                                  },
                                  icon: Icon(
                                    Iconsax.trash_linear,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ] else ...[
                        InkWell(
                          borderRadius: globalBorderRadius,
                          splashColor: theme.colorScheme.primaryContainer
                              .withValues(alpha: 0.1),
                          highlightColor: theme.colorScheme.primaryContainer
                              .withValues(alpha: 0.1),
                          // upload image if not uploading and not already uploaded
                          onTap:
                              isImageUploading ||
                                  imageController!.uploadedImageList.isNotEmpty
                              ? null
                              : () => _pickAndUploadImage(),
                          child: Container(
                            width: width,
                            height: 160,
                            padding: globalMarginAll,
                            decoration: BoxDecoration(
                              borderRadius: globalBorderRadius,
                              color: theme.colorScheme.surface,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Icon(
                                  Iconsax.gallery_add_linear,
                                  color: theme.colorScheme.inversePrimary,
                                  size: 36,
                                ),
                                Text(
                                  'choose_image'.tr,
                                  style: theme.textTheme.bodySmall,
                                ),
                                Container(
                                  padding: symmetricMargin * 6,
                                  decoration: BoxDecoration(
                                    borderRadius: globalBorderRadius * 20,
                                    color: theme.colorScheme.secondaryContainer,
                                  ),
                                  child: Text(
                                    'choose_image_desc'.tr,
                                    style: theme.textTheme.labelMedium!
                                        .copyWith(
                                          color: theme
                                              .colorScheme
                                              .onSecondaryContainer,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 12),
                    if (_uploadedImageValidator() != null)
                      Row(
                        children: [
                          Text(
                            _uploadedImageValidator()!,
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                  ],
                ),
              ],
            )
          : const SizedBox.shrink(),
    );
  }
}
