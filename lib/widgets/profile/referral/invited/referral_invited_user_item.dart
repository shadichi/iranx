// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/referrals/referral_invited_user.dart';

class ReferralInvitedUserItem extends StatelessWidget {
  final ReferralInvitedUser referralSubUser;

  const ReferralInvitedUserItem({super.key, required this.referralSubUser});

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
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        referralSubUser.firstName ?? 'user'.tr,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        referralSubUser.lastName ?? 'unknown'.tr,
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    TextsController().convertDigitsByLocale(
                      referralSubUser.mobile,
                    ),
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
              Text(
                referralSubUser.createdAt.toLocal().toPersianDateStr(
                  showDayStr: true,
                ),
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.outline,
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
              Text(
                'earn_money_from_iranexchange'.tr,
                style: theme.textTheme.bodySmall,
              ),
              Text(
                '${TextsController().convertDigitsByLocale(referralSubUser.profit.toToman()).seRagham()} ${'toman'.tr}',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
