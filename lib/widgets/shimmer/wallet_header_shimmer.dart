// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import 'base/custom_shimmer.dart';

class WalletHeaderShimmer extends StatelessWidget {
  const WalletHeaderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomShimmer(
      child: Container(
        margin: globalMarginAll * 4,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: globalBorderRadius * 2,
        ),
      ),
    );
  }
}
