// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';
import '/../res/iconsax.dart';

class ProfileCryptoWalletItemShimmer extends StatelessWidget {
  const ProfileCryptoWalletItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      margin: globalMargin * 5,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
      ),
      child: Padding(
        padding: globalMarginAll * 3,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  height: 48,
                  margin: globalMargin * 5,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 20,
                    margin: globalMargin * 5,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 10,
                    margin: globalMargin * 5,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    height: 10,
                    width: 50,
                    margin: globalMargin * 5,
                    decoration: BoxDecoration(
                      borderRadius: globalBorderRadius * 1.5,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: globalMargin * 2,
              child: Icon(
                Iconsax.copy_linear,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: globalMargin * 2,
              child: Icon(Iconsax.trash_linear, color: theme.colorScheme.error),
            ),
          ],
        ),
      ),
    );
  }
}
