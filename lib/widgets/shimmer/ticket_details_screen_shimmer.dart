// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../res/iconsax.dart';
import 'base/custom_item_shimmer.dart';
import 'chat_bubble_shimmer.dart';

class TicketDetailsScreenShimmer extends StatelessWidget {
  const TicketDetailsScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomItemShimmer(
      item: Column(
        children: [
          const SizedBox(height: 20),
          const Expanded(
            child: Column(
              children: [
                ChatBubbleShimmer(
                  message: "Hello! How are you",
                  isSentByMe: false,
                ),
                ChatBubbleShimmer(
                  message: "Hi, how are you?",
                  isSentByMe: true,
                ),
                ChatBubbleShimmer(
                  message: "I'm good, thanks!",
                  isSentByMe: false,
                ),
                ChatBubbleShimmer(
                  message: "I'm good, thanks for asking!",
                  isSentByMe: true,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Icon(
                Iconsax.arrow_up_3_linear,
                color: theme.colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 7.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Iconsax.attach_square_linear, size: 32),
            ],
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }
}
