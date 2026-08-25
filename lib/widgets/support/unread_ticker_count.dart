// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/support_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../res/key/all_controllers_key.dart';

class UnreadTicketCount extends StatefulWidget {
  const UnreadTicketCount({super.key});

  @override
  State<UnreadTicketCount> createState() => _UnreadTicketCountState();
}

class _UnreadTicketCountState extends State<UnreadTicketCount> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return supportController.unreadTicketCount.value > 0
        ? Container(
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 2,
              color: theme.colorScheme.errorContainer,
            ),
            padding: symmetricMargin,
            child: Text(
              'new_message_count'.trParams({
                'newMessageCount': TextsController().convertDigitsByLocale(
                  supportController.unreadTicketCount.value.toString(),
                ),
              }),
              style: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          )
        : const SizedBox.shrink();
  }
}
