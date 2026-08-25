// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/received_factor.dart';
import '/../widgets/profile/received_factor/received_factor_modal_item.dart';

class ReceivedFactorModal extends StatefulWidget {
  final ReceivedFactor receivedFactor;

  const ReceivedFactorModal({super.key, required this.receivedFactor});

  @override
  State<ReceivedFactorModal> createState() => _ReceivedFactorModalState();
}

class _ReceivedFactorModalState extends State<ReceivedFactorModal> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 5,
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Text('invoice_details'.tr, style: theme.textTheme.titleMedium),
          const SizedBox(height: 24),
          ReceivedFactorModalItem(
            label: 'payment_code'.tr,
            value: TextsController().convertDigitsByLocale(
              '#${widget.receivedFactor.displayId}',
            ),
          ),
          const SizedBox(height: 12),
          ReceivedFactorModalItem(
            label: 'the_part'.tr,
            value: widget.receivedFactor.module,
          ),
          const SizedBox(height: 12),
          ReceivedFactorModalItem(
            label: 'product_price'.tr,
            value: TextsController().convertDigitsByLocale(
              widget.receivedFactor.price,
            ),
          ),
          const SizedBox(height: 12),
          ReceivedFactorModalItem(
            label: 'total_amount'.tr,
            value:
                '${TextsController().convertDigitsByLocale(widget.receivedFactor.total.toString().toToman().seRagham())}  ${'toman'.tr}',
          ),
          const SizedBox(height: 12),
          ReceivedFactorModalItem(
            label: 'payment_deadline'.tr,
            value:
                '${widget.receivedFactor.expireDate.toLocal().toPersianDateStr()} | ${TextsController().convertDigitsByLocale(TextsController().correctDateTimeType(widget.receivedFactor.expireDate.toLocal().minute))} : ${TextsController().convertDigitsByLocale(TextsController().correctDateTimeType(widget.receivedFactor.expireDate.toLocal().hour))}',
          ),
          const SizedBox(height: 12),
          if (widget.receivedFactor.description != null)
            ReceivedFactorModalItem(
              label: 'description'.tr,
              value: widget.receivedFactor.description ?? "",
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
