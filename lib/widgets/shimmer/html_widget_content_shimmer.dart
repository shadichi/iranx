// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../global_configs.dart';
import '../../controllers/utils/size_controller.dart';
import 'base/custom_item_shimmer.dart';

class HtmlWidgetContentShimmer extends StatelessWidget {
  const HtmlWidgetContentShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);
    return Padding(
      padding: globalMargin * 5,
      child: CustomItemShimmer(
        item: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: width,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 100,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              width: 140,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: width,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: width,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: width,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: width,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 30),
            Center(
              child: Container(
                width: width,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 2.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
