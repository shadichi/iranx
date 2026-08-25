// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../global_configs.dart';
import 'warning_row_item.dart';

class InvoiceWarningsModal extends StatefulWidget {
  const InvoiceWarningsModal({super.key});

  @override
  State<InvoiceWarningsModal> createState() => _InvoiceWarningsModalState();
}

class _InvoiceWarningsModalState extends State<InvoiceWarningsModal> {
  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      padding: globalMargin * 4,
      children: [
        Text('warnings'.tr, style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        WarningRowItem(
          title: 'by_fata_police_cryptocurrency_purchase_may_hold'.tr,
        ),
        const SizedBox(height: 6),
        WarningRowItem(title: 'completing_authentication_required'.tr),
        const SizedBox(height: 6),
        WarningRowItem(title: 'careful_when_choosing_transfer_network'.tr),
        const SizedBox(height: 6),
        WarningRowItem(title: 'be_sure_enter_memo_if_needed'.tr),
        const SizedBox(height: 6),
        WarningRowItem(title: 'avoid_registering_timed_wallet_address'.tr),
        const SizedBox(height: 6),
        WarningRowItem(title: 'be_sure_to_rear_order_details'.tr),
        const SizedBox(height: 16),
        Divider(color: theme.colorScheme.primaryContainer),
        const SizedBox(height: 12),
        Text('guidelines'.tr, style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        WarningRowItem(
          isWarning: false,
          title: 'to_receive_transaction_hash_refer_to_order'.tr,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
