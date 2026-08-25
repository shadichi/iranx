// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/support_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../res/common/color_scheme_finder.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/platform_file_preview.dart';
import '../common/snack_bars.dart';
import '../common/spin_kit_three_bounce.dart';
import '../textfield/custom_text_field.dart';
import '/../res/iconsax.dart';

class TicketInputMessageSection extends StatefulWidget {
  final Function() onSendPressed;
  final TextEditingController messageTextEditingController;
  final bool isClosed;
  final bool isSendingMessage;

  const TicketInputMessageSection({
    super.key,
    required this.onSendPressed,
    required this.messageTextEditingController,
    required this.isClosed,
    required this.isSendingMessage,
  });

  @override
  State<TicketInputMessageSection> createState() =>
      _TicketInputMessageSectionState();
}

class _TicketInputMessageSectionState extends State<TicketInputMessageSection>
    with SingleTickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();

  int uploadImageLimit = 3;

  bool isImageShowBig = false;
  bool showSendIconInTextField = true;

  late AnimationController _animationController;
  late Animation<double> _scaleUpAnimation;

  double imageListHeight = 0;

  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleUpAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Listen for focus changes
    _listenToChangeFocus();
  }

  void _listenToChangeFocus() {
    setState(() {
      if (_focusNode.hasFocus) {
        // Focus gained, handle accordingly
        isImageShowBig = true;

        //Show send button in the text field
        showSendIconInTextField = true;

        // Start the animation when focused
        _animationController.forward();
        imageListHeight = supportController.pickedFiles.value.isNotEmpty
            ? 90
            : 0;
      } else {
        // Focus lost, handle accordingly
        isImageShowBig = false;

        //Don't show send button in the text field
        showSendIconInTextField = false;

        // Reverse the animation when unfocused
        _animationController.reverse();
        imageListHeight = 0;
      }
    });
  }

  Widget sendButton() {
    var theme = Theme.of(context);

    return IconButton(
      onPressed: () async => await widget.onSendPressed(),
      icon: Container(
        padding: globalMarginAll,
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: globalBorderRadius * 2,
          color: ColorSchemeFinder()
              .customColorsFinder()
              .secondaryContainerVariant,
        ),
        child: widget.isSendingMessage
            ? SpinKitThreeBounce(size: 12, color: theme.colorScheme.primary)
            : Icon(
                size: 24,
                Iconsax.arrow_up_3_linear,
                color: theme.colorScheme.outline,
              ),
      ),
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkFileSize() async {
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
          } else {
            supportController.pickedFiles.value.add(img);
          }
        }
      }

      // Listen for focus changes
      _listenToChangeFocus();
    }
  }

  double calculatedContentPadding() {
    //Width of the send button
    const double sendButtonWidth = 50;

    //Default return padding
    const double defaultPadding = 16;

    //Return early if the send icon is visible
    if (showSendIconInTextField) return sendButtonWidth;

    //Default padding when no special conditions apply
    return defaultPadding;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Obx(
      () => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(
            children: [
              if (!showSendIconInTextField) sendButton(),
              const SizedBox(height: 8),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: globalBorderRadius * 7.5,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    padding: globalMargin * 4,
                    duration: const Duration(milliseconds: 300),
                    height: imageListHeight,
                    child: ListView.builder(
                      itemCount: supportController.pickedFiles.value.length,
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                          padding: EdgeInsets.only(
                            left: globalMargin.left * 2,
                            top: globalMarginAll.top * 2,
                          ),
                          child: ClipRRect(
                            borderRadius: globalBorderRadius,
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                AnimatedBuilder(
                                  animation: _scaleUpAnimation,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _scaleUpAnimation.value,
                                      child: child,
                                    );
                                  },
                                  child: PlatformFilePreview(
                                    file: supportController
                                        .pickedFiles
                                        .value[index],
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: globalMarginAll,
                                  child: InkWell(
                                    borderRadius: globalBorderRadius * 20,
                                    onTap: () {
                                      setState(() {
                                        supportController.pickedFiles.value
                                            .removeAt(index);
                                        //update needed height
                                        imageListHeight =
                                            supportController
                                                .pickedFiles
                                                .value
                                                .isNotEmpty
                                            ? 90
                                            : 0;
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
                  Stack(
                    children: [
                      CustomTextField(
                        focusNode: _focusNode,
                        controller: widget.messageTextEditingController,
                        enabled: !widget.isSendingMessage,
                        parentContext: context,
                        textAlignVertical: TextAlignVertical.center,
                        maxLines: 5,
                        minLines: 1,
                        decoration: InputDecoration(
                          prefixIcon:
                              supportController.pickedFiles.value.isNotEmpty &&
                                  !isImageShowBig
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(width: 16),
                                    SizedBox(
                                      height: 40,
                                      child: ListView.builder(
                                        itemCount: supportController
                                            .pickedFiles
                                            .value
                                            .length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        scrollDirection: Axis.horizontal,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                              return Padding(
                                                padding: EdgeInsets.only(
                                                  left: globalMargin.left * 2,
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      globalBorderRadius / 1.5,
                                                  child: PlatformFilePreview(
                                                    file: supportController
                                                        .pickedFiles
                                                        .value[index],
                                                    width: 28,
                                                    height: 28,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              );
                                            },
                                      ),
                                    ),
                                  ],
                                )
                              : null,
                          contentPadding: EdgeInsets.fromLTRB(
                            16,
                            16,
                            calculatedContentPadding(),
                            16,
                          ),
                          enabled: !widget.isClosed,
                          hintText: 'write_message'.tr,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: globalBorderRadius * 7.5,
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: globalBorderRadius * 7.5,
                            borderSide: BorderSide.none,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: globalBorderRadius * 7.5,
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onFocusChange: (value) {
                          _listenToChangeFocus();
                        },
                      ),
                      if (showSendIconInTextField) ...[
                        Positioned(right: 8, bottom: 8, child: sendButton()),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              IconButton(
                onPressed: () async {
                  if (supportController.pickedFiles.value.length <
                      uploadImageLimit) {
                    await _checkFileSize();
                  }
                },
                icon: Icon(
                  size: 32,
                  Iconsax.attach_square_linear,
                  color:
                      supportController.pickedFiles.value.length <
                          uploadImageLimit
                      ? theme.colorScheme.outline
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ],
      ),
    );
  }
}
