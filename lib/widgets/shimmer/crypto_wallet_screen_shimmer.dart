// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import 'base/custom_item_shimmer.dart';
import 'base/custom_list_shimmer.dart';

class CryptoWalletScreenShimmer extends StatelessWidget {
  const CryptoWalletScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Padding(
      padding: globalMargin * 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          CustomItemShimmer(
            item: Container(
              width: 100,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          const SizedBox(height: 8),
          CustomListShimmer(
            listItem: Container(
              width: width,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            itemCount: 3,
          ),
          const SizedBox(height: 12),
          CustomItemShimmer(
            item: Container(
              width: width,
              height: 43,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
