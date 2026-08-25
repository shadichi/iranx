// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';

class ChatBubbleShimmer extends StatelessWidget {
  final String message;
  final bool isSentByMe;

  const ChatBubbleShimmer({
    super.key,
    required this.message,
    required this.isSentByMe,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Align(
      alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: globalMarginAll * 4,
        constraints: const BoxConstraints(
          maxWidth: 200, // Max width for bubbles
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: isSentByMe
              ? BorderRadius.only(
                  topLeft: globalBorderRadius.topLeft * 3,
                  topRight: globalBorderRadius.topRight * 3,
                  bottomLeft: globalBorderRadius.bottomLeft * 3,
                )
              : BorderRadius.only(
                  topLeft: globalBorderRadius.topLeft * 3,
                  topRight: globalBorderRadius.topRight * 3,
                  bottomRight: globalBorderRadius.bottomLeft * 3,
                ),
        ),
        child: SizedBox(height: 45, child: Text(message)),
      ),
    );
  }
}
