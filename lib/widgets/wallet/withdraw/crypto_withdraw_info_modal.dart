// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../widgets/common/tooltip_info_modal.dart';
import '/../widgets/purchase/warnings/warning_row_item.dart';

class CryptoWithdrawInfoModal extends StatefulWidget {
  const CryptoWithdrawInfoModal({super.key});

  @override
  State<CryptoWithdrawInfoModal> createState() =>
      _CryptoWithdrawInfoModalState();
}

class _CryptoWithdrawInfoModalState extends State<CryptoWithdrawInfoModal> {
  @override
  Widget build(BuildContext context) {
    return TooltipInfoModal(
      title: 'cryptocurrency_withdraw'.tr,
      descriptions: [
        WarningRowItem(
          isWarning: false,
          title: 'select_your_desired_crypto'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(isWarning: false, title: 'enter_withdrawal_amount'.tr),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          title: 'enter_destination_wallet_address'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          isBoldText: true,
          title: 'if_cryptocurrency_requires_memo_tag'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(title: 'make_sure_destination_wallet_match'.tr),
        const SizedBox(height: 12),
        WarningRowItem(
          isBoldText: true,
          title: 'in_addition_be_sure_address_entered'.tr,
        ),
      ],
    );
  }
}
