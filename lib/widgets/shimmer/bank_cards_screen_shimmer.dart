// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';

class BankCardsScreenShimmer extends StatelessWidget {
  const BankCardsScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: CustomListShimmer(
              listItem: Container(
                width: width,
                height: 146,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              itemCount: 3,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
