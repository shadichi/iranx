// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../global_configs.dart';
import '/../res/iconsax.dart';

class DepositWithIdWarningSection extends StatelessWidget {
  const DepositWithIdWarningSection({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 10,
                color: theme.colorScheme.tertiaryContainer,
              ),
              child: Padding(
                padding: globalMarginAll,
                child: Icon(
                  Iconsax.danger_linear,
                  size: 20,
                  color: theme.colorScheme.onTertiaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'careful_in_entering_the_amount_and_payment_id'.tr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
