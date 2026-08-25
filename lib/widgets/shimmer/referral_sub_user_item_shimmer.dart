// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';

class ReferralSubUserItemShimmer extends StatelessWidget {
  const ReferralSubUserItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      padding: globalMargin * 4,
      width: width,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100.0,
                    height: 20,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 2),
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
          const SizedBox(height: 8),
          Divider(color: theme.colorScheme.outlineVariant, thickness: 1),
          const SizedBox(height: 16),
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
                width: 70.0,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
