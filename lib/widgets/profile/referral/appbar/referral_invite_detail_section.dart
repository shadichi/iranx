// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../common/spin_kit_three_bounce.dart';
import '/../controllers/profile/referrals_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';
import 'referral_invite_detail_row_item_section.dart';

class ReferralInviteDetailSection extends StatefulWidget {
  final num totalInvited;
  final bool isTotalInviteLoading;
  final bool isWithdrawableSumLoading;

  const ReferralInviteDetailSection({
    super.key,
    required this.totalInvited,
    required this.isTotalInviteLoading,
    required this.isWithdrawableSumLoading,
  });

  @override
  State<ReferralInviteDetailSection> createState() =>
      _ReferralInviteDetailSectionState();
}

class _ReferralInviteDetailSectionState
    extends State<ReferralInviteDetailSection> {
  ReferralController referralController = Get.find(
    tag: AllControllersKey.referralControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: globalMargin * 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: globalBorderRadius * 2,
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('sum_of_invited'.tr, style: theme.textTheme.labelMedium),
                  const SizedBox(height: 4),
                  if (widget.isTotalInviteLoading) ...[
                    SpinKitThreeBounce(
                      color: theme.colorScheme.primary,
                      size: 16,
                    ),
                  ] else ...[
                    Text(
                      '${TextsController().convertDigitsByLocale(widget.totalInvited.toString())} ${'people'.tr}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: globalBorderRadius * 2,
          ),
          padding: globalMargin * 4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              ReferralInviteDetailRowItemSection(
                title: 'sum_of_income'.tr,
                titleStyle: theme.textTheme.labelMedium,
                value:
                    (referralController.totalReferralIncome.settlement +
                            referralController
                                .totalReferralIncome
                                .ableToDeposit +
                            referralController
                                .totalReferralIncome
                                .waitingForSettlement)
                        .toString(),
                valueStyle: theme.textTheme.titleSmall,
                isTotalInviteLoading: widget.isTotalInviteLoading,
                isWithdrawableSumLoading: widget.isWithdrawableSumLoading,
              ),
              ReferralInviteDetailRowItemSection(
                title: '• ${'settlement'.tr}',
                isTotalInviteLoading: widget.isTotalInviteLoading,
                value: referralController.totalReferralIncome.settlement
                    .toString(),
                isWithdrawableSumLoading: widget.isWithdrawableSumLoading,
              ),
              ReferralInviteDetailRowItemSection(
                title: '• ${'depositiable'.tr}',
                isTotalInviteLoading: widget.isTotalInviteLoading,
                value: referralController.totalReferralIncome.ableToDeposit
                    .toString(),
                isWithdrawableSumLoading: widget.isWithdrawableSumLoading,
              ),
              ReferralInviteDetailRowItemSection(
                title: '• ${'waiting_for_settlement'.tr}',
                isTotalInviteLoading: widget.isTotalInviteLoading,
                isWithdrawableSumLoading: widget.isWithdrawableSumLoading,
                value: referralController
                    .totalReferralIncome
                    .waitingForSettlement
                    .toString(),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ],
    );
  }
}
