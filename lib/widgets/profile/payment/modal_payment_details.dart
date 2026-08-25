// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../controllers/utils/size_controller.dart';
import '../../../controllers/utils/text_controller.dart';
import '../../../global_configs.dart';
import '../../../models/payment.dart';
import '../../../res/common/button_style.dart';

class ModalPaymentDetails extends StatelessWidget {
  final Payment payment;

  const ModalPaymentDetails({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Padding(
      padding: globalMargin * 5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Text(
            'payment_details'.tr,
            style: theme.textTheme.titleSmall!.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 18),
          //عنوان
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'title'.tr,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      payment.title,
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          //مبلغ
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'amount'.tr,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 4),
                  Text(
                    "${TextsController().convertDigitsByLocale(payment.price.toToman().seRagham())} ${'toman'.tr}",
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          //تاریخ درخواست
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'request_date'.tr,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      "${payment.createdDate.toLocal().toPersianDateStr(showDayStr: false)} - ${TextsController().convertDigitsByLocale('${TextsController().correctDateTimeType(payment.createdDate.toLocal().hour)}:${TextsController().correctDateTimeType(payment.createdDate.toLocal().minute)}')}",
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          //تاریخ تایید
          if (payment.verifyDate != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'verify_date'.tr,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        "${payment.verifyDate!.toLocal().toPersianDateStr(showDayStr: false)} - ${TextsController().convertDigitsByLocale('${TextsController().correctDateTimeType(payment.verifyDate!.toLocal().hour)}:${TextsController().correctDateTimeType(payment.verifyDate!.toLocal().minute)}')}",
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          if (payment.settlementDate != null)
            Column(
              children: [
                const SizedBox(height: 12),
                // تاریخ واریز
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'settlement_date'.tr,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            "${payment.settlementDate!.toLocal().toPersianDateStr(showDayStr: false)} - ${TextsController().convertDigitsByLocale('${TextsController().correctDateTimeType(payment.settlementDate!.toLocal().hour)}:${TextsController().correctDateTimeType(payment.settlementDate!.toLocal().minute)}')}",
                            style: theme.textTheme.labelLarge!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

          if (payment.userDescription != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                //توضیحات
                Text(
                  'description'.tr,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  TextsController().htmlParser(payment.userDescription!),
                  textDirection: TextsController().getDirectionByLocale(),
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: width,
            child: FilledButton(
              style: buttonStyle.copyWith(
                backgroundColor: WidgetStateProperty.all(
                  theme.colorScheme.secondaryContainer,
                ),
              ),
              onPressed: () {
                AppNavigator.pop();
              },
              child: Text(
                'close'.tr,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
