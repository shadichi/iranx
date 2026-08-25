// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/utils/text_controller.dart';
import '../../common/row_column_item_section.dart';
import '/../global_configs.dart';
import '/../models/profile/order/order_item.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/custom_status_section.dart';

class OrderCardWidget extends StatelessWidget {
  final OrderItem orderItem;

  const OrderCardWidget({super.key, required this.orderItem});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: globalBorderRadius * 2),
      elevation: 0,
      child: Padding(
        padding: globalMargin * 4,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    TextsController().convertDigitsByLocale(
                      "${orderItem.createdAt.toLocal().toPersianDateStr(showDayStr: true)} . ${TextsController().extractTimeFromDateTime(orderItem.createdAt.toLocal())}",
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                CustomStatusSection(status: orderItem.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius,
                      ),
                      child: CustomCachedNetworkImage(
                        imageUrl: orderItem.productMediaUrl ?? nullString,
                        needAuth: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      orderItem.productName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Text(
                  //sample type -> sell_to_iranicard
                  //sample tr -> فروش به ایران اکسچنچ
                  //sample after split -> فروش
                  orderItem.type.tr.split(' ').isEmpty
                      ? orderItem.type.tr
                      : orderItem.type.tr.split(' ')[0],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 10),
            RowColumnItemSection(
              title: 'order_number'.tr,
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      TextsController().convertDigitsByLocale(
                        orderItem.displayId,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              needDivider: false,
            ),
            const SizedBox(height: 8),
            Divider(color: theme.colorScheme.secondaryContainer, thickness: 1),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'order_payment'.tr,
              value: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    TextsController().convertDigitsByLocale(
                      orderItem.orderTotal.toToman().seRagham(),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'toman'.tr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              needDivider: false,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
