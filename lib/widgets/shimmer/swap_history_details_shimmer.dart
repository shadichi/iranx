// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';

class SwapHistoryDetailsShimmer extends StatefulWidget {
  const SwapHistoryDetailsShimmer({super.key});

  @override
  State<SwapHistoryDetailsShimmer> createState() =>
      _SwapHistoryDetailsShimmerState();
}

class _SwapHistoryDetailsShimmerState extends State<SwapHistoryDetailsShimmer> {
  @override
  Widget build(BuildContext context) {
    var height = SizeController().getHeightOfScreen(context);
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);

    return CustomItemShimmer(
      item: SizedBox(
        width: width,
        height: height,
        child: ListView(
          padding: globalMargin * 5,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  width: 100.0,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            rowItemShimmerWidget,
            const SizedBox(height: 16),
            rowItemShimmerWidget,
            const SizedBox(height: 16),
            rowItemShimmerWidget,
          ],
        ),
      ),
    );
  }

  Widget get rowItemShimmerWidget {
    ThemeData theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Container(
            height: 30,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
      ],
    );
  }
}
