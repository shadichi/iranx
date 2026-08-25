// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../res/iconsax.dart';

/// OrderCardItemShimmer is used in ReceivedFactorsShimmer as well due to high similarity
class OrderFactorCardItemShimmer extends StatelessWidget {
  const OrderFactorCardItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
      ),
      child: Container(
        padding: globalMarginAll * 4,
        width: width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 70.0,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 100.0,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 100,
                  height: 30,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: globalBorderRadius,
                  ),
                  padding: globalMarginAll * 2,
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 20,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: globalBorderRadius * 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Divider(color: theme.colorScheme.secondaryContainer, thickness: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Iconsax.card_tick_linear),
                    const SizedBox(width: 8),
                    Container(
                      width: 70.0,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: 70.0,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
