// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';

class ReferralIncomeItemShimmer extends StatelessWidget {
  const ReferralIncomeItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      padding: globalMarginAll * 4,
      width: width,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 80.0,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 110.0,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: theme.colorScheme.secondaryContainer, thickness: 1),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 50.0,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              Container(
                width: 80,
                height: 24,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius * 4,
                ),
                padding: symmetricMargin * 4,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
