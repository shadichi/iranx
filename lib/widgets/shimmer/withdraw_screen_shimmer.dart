// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';

class WithdrawScreenShimmer extends StatelessWidget {
  const WithdrawScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomItemShimmer(
      item: Padding(
        padding: globalMarginAll * 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: width,
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: globalBorderRadius,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 100,
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: globalBorderRadius,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: width,
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: globalBorderRadius,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: width,
              height: 50,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: globalBorderRadius,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: width - 100,
              height: 20,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: globalBorderRadius,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
