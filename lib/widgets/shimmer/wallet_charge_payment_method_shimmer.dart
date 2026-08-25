// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../res/iconsax.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/base/custom_shimmer.dart';

class WalletChargePaymentMethodShimmer extends StatelessWidget {
  const WalletChargePaymentMethodShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomShimmer(
      child: CustomListShimmer(
        itemCount: 3,
        listItem: Column(
          children: [
            Row(
              children: [
                Container(
                  height: 25,
                  width: 25,
                  margin: globalMargin * 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 15,
                      width: 140,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: globalBorderRadius,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 15,
                      width: 110,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: globalBorderRadius,
                      ),
                    ),
                  ],
                ),
                Expanded(child: Container()),
                Icon(
                  Iconsax.arrow_left_2_linear,
                  color: theme.colorScheme.outline,
                  size: 24,
                ),
                const SizedBox(width: 12),
              ],
            ),
            const SizedBox(height: 6),
            Divider(color: theme.colorScheme.surfaceContainerHighest),
          ],
        ),
      ),
    );
  }
}
