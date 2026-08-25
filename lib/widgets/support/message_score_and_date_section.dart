// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_chat_core/flutter_chat_core.dart' as chattypes;
import 'package:get/get.dart';

// Project imports:
import '../../res/enum/custom_snackbar_position.dart';
import '../common/snack_bars.dart';
import '/../controllers/profile/support_controller.dart';
import '/../controllers/theme_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/enum/support/message_score.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class MessageScoreAndDateSection extends StatefulWidget {
  final bool isUserMessage;
  final chattypes.Message message;

  const MessageScoreAndDateSection({
    super.key,
    required this.message,
    required this.isUserMessage,
  });

  @override
  State<MessageScoreAndDateSection> createState() =>
      _MessageScoreAndDateSectionState();
}

class _MessageScoreAndDateSectionState
    extends State<MessageScoreAndDateSection> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  MessageScore score = MessageScore.none;
  String messageId = '';

  List<bool> isLoading = [false, false, false];

  @override
  initState() {
    super.initState();
    messageId = widget.message.metadata?['message_id'] ?? '';

    if (widget.message.metadata?['score'] != null) {
      score = widget.message.metadata?['score'];
    }
    setState(() {});
  }

  Future<void> submitMessageScore(
    MessageScore score,
    String id,
    int loadingIndex,
  ) async {
    setState(() {
      isLoading[loadingIndex] = true;
    });

    //set score status immediately
    setState(() {
      this.score = score;
    });

    final result = await supportController.submitScore(id, score);
    if (!result) {
      //if have error change the status to default
      setState(() {
        this.score = MessageScore.none;
      });
      showSnackBar(
        title: 'error'.tr,
        message: supportController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isLoading[loadingIndex] = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    bool isNotClickable =
        isLoading.contains(true) ||
        score != MessageScore.none ||
        messageId == '';

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (!widget.isUserMessage)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 6),
              InkWell(
                onTap: isNotClickable
                    ? null
                    : () async => await submitMessageScore(
                        MessageScore.bad,
                        messageId,
                        0,
                      ),
                borderRadius: globalBorderRadius * 4,
                child: Icon(
                  Iconsax.emoji_sad_linear,
                  color: score == MessageScore.bad
                      ? theme.colorScheme.error
                      : theme.colorScheme.outline,
                  size: 20,
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: isNotClickable
                    ? null
                    : () async => await submitMessageScore(
                        MessageScore.normal,
                        messageId,
                        1,
                      ),
                borderRadius: globalBorderRadius * 4,
                child: Icon(
                  Iconsax.emoji_normal_linear,
                  color: score == MessageScore.normal
                      ? themeController.currentTheme == ThemeMode.light
                            ? const Color(0xFF9B6108)
                            : const Color(0xFFFFEABC)
                      : theme.colorScheme.outline,
                  size: 20,
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: isNotClickable
                    ? null
                    : () async => await submitMessageScore(
                        MessageScore.good,
                        messageId,
                        2,
                      ),
                borderRadius: globalBorderRadius * 4,
                child: Icon(
                  Iconsax.emoji_happy_linear,
                  color: score == MessageScore.good
                      ? ColorSchemeFinder().customColorsFinder().success
                      : theme.colorScheme.outline,
                  size: 20,
                ),
              ),
            ],
          ),
        if (widget.message.createdAt != null)
          Padding(
            padding: globalMargin,
            child: Text(
              TextsController().convertMillisToJalali(
                widget.message.createdAt!.millisecondsSinceEpoch,
                needDate: false,
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
      ],
    );
  }
}
