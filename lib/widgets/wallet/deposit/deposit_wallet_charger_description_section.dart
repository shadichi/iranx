// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class DepositWalletChargerDescriptionSection extends StatelessWidget {
  const DepositWalletChargerDescriptionSection({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 24),
        RichText(
          text: TextSpan(
            style: theme.textTheme.labelSmall,
            children: [
              TextSpan(
                text: 'this_amount_should_be_through'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              TextSpan(
                text: "satna_paya".tr,
                style: theme.textTheme.titleSmall,
              ),
              TextSpan(
                text: "deposited_into_the_account_of_paliz".tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'after_deposit_your_wallet_automatically_charged'.tr,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
