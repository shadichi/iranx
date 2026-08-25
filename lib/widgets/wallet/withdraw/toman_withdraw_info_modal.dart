// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../widgets/common/tooltip_info_modal.dart';
import '/../widgets/purchase/warnings/warning_row_item.dart';

class TomanWithdrawInfoModal extends StatefulWidget {
  const TomanWithdrawInfoModal({super.key});

  @override
  State<TomanWithdrawInfoModal> createState() => _TomanWithdrawInfoModalState();
}

class _TomanWithdrawInfoModalState extends State<TomanWithdrawInfoModal> {
  @override
  Widget build(BuildContext context) {
    return TooltipInfoModal(
      title: 'toman_withdraw'.tr,
      descriptions: [
        WarningRowItem(
          isWarning: false,
          title: 'enter_amount_you_want_to_withdraw'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          title: 'select_destination_account'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(isWarning: false, title: 'submit_settlement_request'.tr),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          title: 'withdrawal_amount_will_deposited'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(title: 'if_you_need_to_follow_up'.tr),
      ],
    );
  }
}
