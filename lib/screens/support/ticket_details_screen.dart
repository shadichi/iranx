// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:flutter_chat_core/flutter_chat_core.dart' as chattypes;
import 'package:flutter_chat_ui/flutter_chat_ui.dart' as chatui;
import 'package:get/get.dart';
import 'package:html/parser.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/size_controller.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/status_types.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/custom_cached_network_image.dart';
import '../../widgets/common/snack_bars.dart';
import '../../widgets/support/ticket_input_message_section.dart';
import '/../../models/support/media.dart';
import '/../../models/support/message.dart';
import '/../../models/support/ticket.dart';
import '/../controllers/profile/support_controller.dart';
import '/../controllers/utils/download_manager_controller.dart';
import '/../controllers/utils/image_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../res/enum/support/sender_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/spin_kit_three_bounce.dart';
import '/../widgets/shimmer/ticket_details_screen_shimmer.dart';
import '/../widgets/support/full_screen_image_slider_screen.dart';
import '/../widgets/support/message_score_and_date_section.dart';
import '/../widgets/textfield/custom_text_field.dart';

// ignore: depend_on_referenced_packages

class TicketDetailsScreen extends StatefulWidget {
  final String? source;
  final String ticketId;

  const TicketDetailsScreen({super.key, this.source, required this.ticketId});

  @override
  State<TicketDetailsScreen> createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends State<TicketDetailsScreen> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );
  ImageController imageController = ImageController();

  //chat input related vars
  String messageText = '';

  TextEditingController messageTextEditingController = TextEditingController();

  Ticket? ticket;
  bool isClosed = false;
  bool isLoading = true;
  bool isTicketClosing = false;
  bool isImagesUploading = false;
  bool isFileDownloading = false;
  bool isSendingMessage = false;

  Future<void> _handleTicketDetails() async {
    setState(() => isLoading = true);
    supportController.setRefreshTicketList = false;
    await _getTicketDetail();
    setState(() => isLoading = false);
  }

  Future<void> _getTicketDetail() async {
    final isSuccess = await supportController.getTicketDetailsById(
      widget.ticketId,
    );

    if (!isSuccess) {
      showSnackBar(
        title: 'error'.tr,
        message: supportController.apiMessage,
        type: SnackBarType.fail,
      );
      return;
    }

    ticket = supportController.ticket;
    isClosed = ticket!.status.status == StatusFlags.closed;

    for (final msg in ticket!.messages) {
      _addTicketMessage(msg);
    }
  }

  void _addTicketMessage(Message msg) {
    final authorId = msg.senderType == SenderType.user
        ? supportController.user.id
        : supportController.sender.id;

    final textMessage = chattypes.Message.text(
      authorId: authorId,
      createdAt: msg.createdAt,
      id: supportController.uuid.v4(),
      text:
          '${parseFragment(msg.content).text!}\n${msg.operator.firstName} ${msg.operator.lastName}',
      metadata: {'score': msg.score, 'message_id': msg.id},
    );
    supportController.addNewMessage(textMessage);

    for (final media in msg.medias) {
      _addTicketMediaMessage(media, authorId: authorId, message: msg);
    }
  }

  void _addTicketMediaMessage(
    Media media, {
    required String authorId,
    required Message message,
  }) {
    final metadata = {'score': message.score, 'message_id': message.id};

    if (media.name.contains('.pdf')) {
      supportController.addNewMessage(
        chattypes.Message.file(
          id: supportController.uuid.v4(),
          authorId: authorId,
          name: media.name,
          source: media.url,
          metadata: metadata,
        ),
      );
      return;
    }

    supportController.addNewMessage(
      chattypes.Message.image(
        id: supportController.uuid.v4(),
        authorId: authorId,
        source: media.url,
        metadata: metadata,
      ),
    );
  }

  Future<void> _submitAnswerInTicket() async {
    bool isSuccess = await supportController.submitAnswerInTicket(
      ticket!.id,
      messageText,
      imageController.uploadedImageList,
    );

    if (!isSuccess) {
      showSnackBar(
        title: 'error'.tr,
        message: supportController.apiMessage,
        type: SnackBarType.fail,
      );
      await supportController.removeLastMessage();
    } else {
      supportController.pickedFiles.value.clear();
      imageController.uploadedImageList.clear();
    }
  }

  Future<void> _uploadImages() async {
    setState(() => isImagesUploading = true);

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
      supportController.pickedFiles.value.clear();
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: imageController.apiMessage,
        type: SnackBarType.fail,
      );
      supportController.pickedFiles.value.clear();
      imageController.uploadedImageList.clear();
    }

    setState(() => isImagesUploading = false);
  }

  Future<void> _handleSendPressed() async {
    if (messageTextEditingController.text.trim().isEmpty) {
      showSnackBar(
        title: 'error'.tr,
        message: 'please_first_insert_message'.tr,
        type: SnackBarType.fail,
      );
      return;
    }

    setState(() {
      //set the message then clear it to not show in text field
      messageText = messageTextEditingController.text;
      messageTextEditingController.text = '';
      isSendingMessage = true;
    });

    final textMessage = chattypes.Message.text(
      authorId: supportController.user.id,
      createdAt: DateTime.now(),
      id: supportController.uuid.v4(),
      text: messageText,
    );

    setState(() {
      supportController.addNewMessage(textMessage);
    });

    if (supportController.pickedFiles.value.isNotEmpty) {
      await _uploadImages();
    }
    await _submitAnswerInTicket();

    setState(() {
      isSendingMessage = false;
    });
  }

  Future<void> _closeTicket() async {
    if (ticket == null) return;

    setState(() => isTicketClosing = true);

    bool isSuccess = await supportController.closeTicket(ticket!.id);

    setState(() {
      isClosed = isSuccess;
      isTicketClosing = false;
    });
  }

  Future<void> _openImageMessages(chattypes.Message tappedMessage) async {
    if (ticket == null) return;

    if (tappedMessage is chattypes.ImageMessage) {
      AppNavigator.push(
        id: RoutesName.fullImageSliderScreen,
        page: FullScreenImageSliderScreen(
          imageUrls: [(tappedMessage.source, false)],
          currentActiveIndex: 0,
          ticketDisplayID: ticket!.displayId,
        ),
        withTransition: true,
      );
      return;
    }

    if (tappedMessage is chattypes.FileMessage) {
      setState(() {
        isFileDownloading = true;
      });
      bool isSuccess = await DownloadManagerController().downloadAndShare(
        tappedMessage.source,
        tappedMessage.name,
        'application/pdf',
        context,
      );

      if (isSuccess) {
        showSnackBar(
          title: 'success'.tr,
          message: 'downloaded_successfully'.tr,
          type: SnackBarType.success,
        );
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: 'download_failed'.tr,
          type: SnackBarType.fail,
        );
      }
      setState(() {
        isFileDownloading = false;
      });
    }
  }

  @override
  void initState() {
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      supportController.resetMessage();
      await _handleTicketDetails();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: ticket == null
          ? AppBar()
          : AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: theme.colorScheme.onInverseSurface,
              backgroundColor: theme.colorScheme.onInverseSurface,
              automaticallyImplyLeading: false,
              leading: CustomBackButton(
                onTap: () => AppNavigator.goNamed(
                  routeName: RoutesName.ticketsScreen,
                  extra: {'source': widget.source},
                ),
              ),
              titleSpacing: 0.0,
              title: isLoading
                  ? Container()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TextsController().convertDigitsByLocale(
                            '#${ticket!.displayId}',
                          ),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          ticket!.title.replaceAll(
                            'iranicard'.tr,
                            'iran_exchange'.tr,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
              centerTitle: false,
              actions: [
                const SizedBox(width: 5),
                if (isTicketClosing)
                  Padding(
                    padding: globalMargin * 2,
                    child: SpinKitThreeBounce(
                      color: theme.colorScheme.primary,
                      size: 13,
                    ),
                  )
                else if (!isLoading && !isClosed)
                  PopupMenuButton<String>(
                    onSelected: (String value) {
                      if (value == 'close_ticket') {
                        if (!isTicketClosing) {
                          _closeTicket();
                        }
                      }
                    },
                    icon: Icon(
                      size: 24,
                      Iconsax.more_linear,
                      color: theme.colorScheme.outline,
                    ),
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem(
                        value: 'close_ticket',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Iconsax.slash_linear,
                              size: 24,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'close_ticket'.tr,
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(width: 16),
              ],
              bottom: const BottomAppBarSection(isDivider: true),
            ),
      isContentFailed: ticket == null && !isLoading,
      isContentLoading: isLoading,
      loadingBuilder: (BuildContext context) {
        return const TicketDetailsScreenShimmer();
      },
      errorBuilder: (BuildContext context) {
        return CustomErrorWidget(
          onRetry: () async => await _handleTicketDetails(),
        );
      },
      padding: globalMargin * 4,
      bodyBuilder: (BuildContext context) => Column(
        children: [
          Expanded(
            child: chatui.Chat(
              currentUserId: supportController.user.id,
              resolveUser: supportController.resolveUser,
              chatController: supportController.chatController,
              backgroundColor: theme.colorScheme.surface,
              theme: chattypes.ChatTheme.fromThemeData(theme),
              onMessageTap:
                  (context, tappedMessage, {required index, required details}) {
                    _openImageMessages(tappedMessage);
                  },
              builders: chattypes.Builders(
                composerBuilder: (_) => const SizedBox.shrink(),
                chatAnimatedListBuilder: (context, itemBuilder) {
                  return chatui.ChatAnimatedListReversed(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemBuilder: itemBuilder,
                  );
                },
                imageMessageBuilder:
                    (
                      context,
                      imageMessage,
                      index, {
                      required isSentByMe,
                      groupStatus,
                    }) {
                      return InkWell(
                        onTap: () => _openImageMessages(imageMessage),
                        child: ClipRRect(
                          borderRadius: globalBorderRadius * 2,
                          child: CustomCachedNetworkImage(
                            imageUrl: imageMessage.source,
                            needAuth: true,
                            width: 150,
                            height: 150,
                          ),
                        ),
                      );
                    },
                fileMessageBuilder:
                    (
                      context,
                      fileMessage,
                      index, {
                      required isSentByMe,
                      groupStatus,
                    }) {
                      return Container(
                        width: 200,
                        padding: globalMarginAll * 2,
                        child: isFileDownloading
                            ? SpinKitThreeBounce(
                                size: 20.0,
                                color: theme.colorScheme.primary,
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.download_sharp,
                                    size: 30,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    fileMessage.name,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                      );
                    },
                chatMessageBuilder:
                    (
                      context,
                      message,
                      index,
                      animation,
                      child, {
                      isRemoved,
                      required isSentByMe,
                      groupStatus,
                    }) {
                      return _bubbleBuilder(child, message: message);
                    },
              ),
            ),
          ),
          if (!isClosed) ...[
            TicketInputMessageSection(
              onSendPressed: _handleSendPressed,
              messageTextEditingController: messageTextEditingController,
              isClosed: isClosed,
              isSendingMessage: isSendingMessage,
            ),
          ] else ...[
            CustomTextField(
              enabled: false,
              parentContext: context,
              decoration: InputDecoration(
                hintText: 'is_close_ticket'.tr,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                disabledBorder: OutlineInputBorder(
                  borderRadius: globalBorderRadius * 7.5,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _bubbleBuilder(Widget child, {required chattypes.Message message}) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);
    bool isUserMessage = supportController.user.id == message.authorId;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: isUserMessage ? .start : .end,
      children: [
        // Message bubble
        Container(
          constraints: BoxConstraints(maxWidth: width * 0.7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: globalBorderRadius.topLeft * 4,
              topRight: globalBorderRadius.topRight * 4,
              bottomLeft: isUserMessage
                  ? globalBorderRadius.bottomLeft * 4
                  : globalBorderRadius.bottomLeft / 2,
              bottomRight: isUserMessage
                  ? globalBorderRadius.bottomLeft / 2
                  : globalBorderRadius.bottomRight * 4,
            ),
            color: isUserMessage
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.primary.withValues(alpha: 0.05),
          ),
          margin: EdgeInsets.only(top: globalMarginAll.top * 5),
          child: child,
        ),
        const SizedBox(height: 4),
        MessageScoreAndDateSection(
          message: message,
          isUserMessage: isUserMessage,
        ),
      ],
    );
  }
}
