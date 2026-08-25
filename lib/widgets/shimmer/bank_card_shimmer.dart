// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';

class BanksCardsShimmer extends StatelessWidget {
  const BanksCardsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      width: 100.0,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 1.5,
        color: theme.colorScheme.surfaceContainerHighest,
      ),
    );
  }
}
