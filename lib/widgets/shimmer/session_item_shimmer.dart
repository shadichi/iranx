// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';

class SessionItemShimmer extends StatelessWidget {
  const SessionItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox(width: 16),
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 100,
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 100,
                  height: 15,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Divider(color: theme.colorScheme.surfaceContainerHighest),
      ],
    );
  }
}
