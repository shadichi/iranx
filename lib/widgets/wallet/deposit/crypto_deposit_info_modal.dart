// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../widgets/common/tooltip_info_modal.dart';
import '/../widgets/purchase/warnings/warning_row_item.dart';

class CryptoDepositInfoModal extends StatelessWidget {
  const CryptoDepositInfoModal({super.key});

  @override
  Widget build(BuildContext context) {
    return TooltipInfoModal(
      title: 'cryptocurrency_wallet_recharge'.tr,
      descriptions: [
        WarningRowItem(
          isWarning: false,
          title: 'select_your_desired_encryption'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          title: 'destination_wallet_will_displayed'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          title: 'transfer_wallet_will_displayed'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(
          isWarning: false,
          title: 'your_wallet_automatically_charged'.tr,
        ),
        const SizedBox(height: 12),
        WarningRowItem(title: 'deposit_other_crypto_currencies_to_address'.tr),
        const SizedBox(height: 12),
      ],
    );
  }
}
