// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';

class PortfolioItemShimmer extends StatelessWidget {
  final bool needDivider;

  const PortfolioItemShimmer({super.key, this.needDivider = true});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomItemShimmer(
      item: Column(
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 100,
                height: 20,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              Expanded(child: Container()),
              Container(
                width: 60,
                height: 20,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
            ],
          ),
          if (needDivider) ...[
            const SizedBox(height: 16),
            Divider(height: 1, color: theme.colorScheme.secondaryContainer),
          ],
        ],
      ),
    );
  }
}
