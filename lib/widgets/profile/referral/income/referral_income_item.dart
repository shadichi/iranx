// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/referrals/referral_income.dart';
import '/../widgets/common/custom_status_section.dart';

class ReferralIncomeItem extends StatelessWidget {
  final ReferralIncome referralIncome;

  const ReferralIncomeItem({super.key, required this.referralIncome});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
      ),
      padding: globalMargin * 4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                referralIncome.moduleSlug,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 10),
              Text(
                referralIncome.createdAt.toLocal().toPersianDateStr(
                  showDayStr: true,
                ),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(thickness: 1, color: theme.colorScheme.secondaryContainer),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'amount'.tr}: ${TextsController().convertDigitsByLocale(referralIncome.amount.toToman()).seRagham()} ${'toman'.tr}',
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              CustomStatusSection(status: referralIncome.status),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
