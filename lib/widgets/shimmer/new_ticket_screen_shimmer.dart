// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import 'base/custom_item_shimmer.dart';

class NewTicketScreenShimmer extends StatelessWidget {
  const NewTicketScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomItemShimmer(
      item: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Container(
            height: 20,
            width: width / 2.5,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 48,
            width: width,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: theme.colorScheme.outlineVariant, height: 1),
          const SizedBox(height: 20),
          Container(
            height: 20,
            width: width / 2.5,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 48,
            width: width,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: theme.colorScheme.outlineVariant, height: 1),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
