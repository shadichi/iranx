// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/shimmer/base/custom_grid_shimmer.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/base/custom_shimmer.dart';

class FaqShimmer extends StatelessWidget {
  const FaqShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);
    final double categoryWidth = width / 2 - 58;

    return CustomShimmer(
      child: Padding(
        padding: globalMarginAll * 4,
        child: ListView(
          children: [
            Row(
              children: [
                Container(
                  width: 130,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomGridShimmer(
              item: Container(
                width: categoryWidth,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              itemCount: 5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.5,
            ),
            const SizedBox(height: 50),
            Row(
              children: [
                Container(
                  width: 130,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            CustomListShimmer(
              itemCount: 2,
              listItem: Column(
                children: [
                  Container(
                    width: width - 16,
                    height: 45,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  Divider(color: theme.colorScheme.surfaceContainerHighest),
                ],
              ),
            ),
            Container(
              width: width - 16,
              height: 45,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
