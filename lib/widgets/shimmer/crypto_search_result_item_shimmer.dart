// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';

class CryptoSearchResultItemShimmer extends StatelessWidget {
  const CryptoSearchResultItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Container(
      height: 72,
      padding: globalMargin * 5,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: globalBorderRadius * 2,
            child: Container(
              height: 32,
              width: 32,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50.0,
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 5),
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
          ),
          SizedBox(
            height: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 50.0,
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  width: 30.0,
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
