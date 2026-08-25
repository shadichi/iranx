// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/iconsax.dart';
import 'base/custom_shimmer.dart';

class DiscountCryptoCalculatorShimmer extends StatelessWidget {
  const DiscountCryptoCalculatorShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomShimmer(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: globalBorderRadius * 1.5,
          border: Border.all(color: theme.colorScheme.surfaceContainerLowest),
        ),
        padding: globalMargin * 4,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  height: 18,
                  width: 120,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerLowest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerLowest,
              ),
            ),
            const SizedBox(height: 16),
            Icon(
              size: 32,
              Iconsax.arrange_circle_linear,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerLowest,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 18,
                  width: 70,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerLowest,
                  ),
                ),
                Container(
                  height: 18,
                  width: 120,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerLowest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              height: 45,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerLowest,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
