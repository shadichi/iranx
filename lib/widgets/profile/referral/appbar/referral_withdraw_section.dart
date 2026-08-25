// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../../res/enum/custom_snackbar_position.dart';
import '../../../common/snack_bars.dart';
import '../../../common/spin_kit_three_bounce.dart';
import '/../controllers/profile/referrals_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';
import '/../res/key/all_controllers_key.dart';

class ReferralWithdrawSection extends StatefulWidget {
  final bool isTotalInviteLoading;
  final bool isWithdrawableSumLoading;

  const ReferralWithdrawSection({
    super.key,
    required this.isTotalInviteLoading,
    required this.isWithdrawableSumLoading,
  });

  @override
  State<ReferralWithdrawSection> createState() =>
      _ReferralWithdrawSectionState();
}

class _ReferralWithdrawSectionState extends State<ReferralWithdrawSection> {
  ReferralController referralController = Get.find(
    tag: AllControllersKey.referralControllerKey,
  );

  Future<void> _withdrawReferralIncome() async {
    referralController.isSettlementLoading.value = true;

    await referralController.withdrawReferralIncome().then((isSuccess) async {
      if (isSuccess) {
        //update sum after referral withdrawal
        await referralController.getReferralSum();
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: referralController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });
    referralController.isSettlementLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        color: theme.colorScheme.primary,
      ),
      child: Padding(
        padding: globalMargin * 5,
        child: Column(
          children: [
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'withdrawable_income'.tr,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.primaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (widget.isWithdrawableSumLoading) ...[
                      SpinKitThreeBounce(
                        color: theme.colorScheme.onPrimary,
                        size: 16,
                      ),
                    ] else ...[
                      Obx(
                        () => Text(
                          '${TextsController().convertDigitsByLocale(referralController.totalReferralIncome.ableToDeposit.toToman()).seRagham()} ${'toman'.tr}',
                          style: theme.textTheme.titleLarge!.copyWith(
                            color: referralController.isSettlementLoading.value
                                ? theme.colorScheme.onPrimary.withValues(
                                    alpha: 0.5,
                                  )
                                : theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Obx(
                  () => FilledButton(
                    style: buttonStyle.copyWith(
                      backgroundColor: WidgetStateProperty.all(
                        theme.colorScheme.onPrimary,
                      ),
                    ),
                    onPressed: referralController.isSettlementLoading.value
                        ? null
                        : () async => await _withdrawReferralIncome(),
                    child: Text(
                      'withdraw_request'.tr,
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
