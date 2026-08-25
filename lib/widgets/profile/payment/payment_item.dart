// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/utils/size_controller.dart';
import '../../../controllers/utils/text_controller.dart';
import '../../../global_configs.dart';
import '../../../models/payment.dart';
import '../../common/custom_modal_bottom_sheet.dart';
import '../../common/custom_status_section.dart';
import 'modal_payment_details.dart';

class PaymentItem extends StatelessWidget {
  final Payment payment;

  const PaymentItem({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Card(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: globalBorderRadius * 2),
      elevation: 0,
      child: InkWell(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        borderRadius: globalBorderRadius * 2,
        onTap: () {
          CustomModalBottomSheet(
            bottomSheetModal: ModalPaymentDetails(payment: payment),
            bottomSafeArea: true,
          ).openBottomSheet(context: context);
        },
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: globalMargin * 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        payment.title,
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 4),
                        CustomStatusSection(status: payment.status),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // قیمت
              Padding(
                padding: globalMargin * 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'amount'.tr,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontSize: 12,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 4),
                        Text(
                          "${TextsController().convertDigitsByLocale(payment.price.toToman().seRagham())} ${'toman'.tr}",
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              payment.settlementDate != null
                  ? Padding(
                      padding: globalMargin * 4,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'settlement_date'.tr,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "${payment.settlementDate!.toLocal().toPersianDateStr(showDayStr: false)} - ${TextsController().convertDigitsByLocale('${TextsController().correctDateTimeType(payment.settlementDate!.toLocal().hour)}:${TextsController().correctDateTimeType(payment.settlementDate!.toLocal().minute)}')} ",
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    )
                  : payment.verifyDate != null
                  ? Padding(
                      padding: globalMargin * 4,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'verify_date'.tr,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "${payment.verifyDate!.toLocal().toPersianDateStr(showDayStr: false)} - ${TextsController().convertDigitsByLocale('${TextsController().correctDateTimeType(payment.verifyDate!.toLocal().hour)}:${TextsController().correctDateTimeType(payment.verifyDate!.toLocal().minute)}')} ",
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
              const SizedBox(height: 12),
              Divider(color: theme.colorScheme.outline.withValues(alpha: 0.12)),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'more_details'.tr,
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: theme.colorScheme.primary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
