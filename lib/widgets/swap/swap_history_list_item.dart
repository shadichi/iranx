// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/swap/swap_controller.dart';
import '../../models/route/routes_name.dart';
import '../../models/swap/swap_history.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/custom_cached_network_image.dart';
import '../common/custom_status_section.dart';
import '../common/row_column_item_section.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';
import '/../res/iconsax.dart';

class SwapHistoryListItem extends StatefulWidget {
  final SwapHistory swapHistory;

  const SwapHistoryListItem({super.key, required this.swapHistory});

  @override
  State<SwapHistoryListItem> createState() => _SwapHistoryListItemState();
}

class _SwapHistoryListItemState extends State<SwapHistoryListItem> {
  SwapController swapController = Get.find(
    tag: AllControllersKey.swapControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    TextStyle? valueTextStyle = theme.textTheme.labelMedium;

    return Container(
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
      ),
      padding: globalMargin * 3,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${widget.swapHistory.createdAt.toLocal().toPersianDateStr(showDayStr: true)} - ${TextsController().convertDigitsByLocale(TextsController().extractTimeFromDateTime(widget.swapHistory.createdAt.toLocal()))}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
              CustomStatusSection(status: widget.swapHistory.state),
            ],
          ),
          const SizedBox(height: 12),
          RowColumnItemSection(
            title: 'swap'.tr,
            needDivider: false,
            value: Row(
              mainAxisAlignment: .end,
              children: [
                Text(
                  widget.swapHistory.destination.faName,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(width: 4),
                CustomCachedNetworkImage(
                  width: 20,
                  height: 20,
                  imageUrl: widget.swapHistory.destination.logo,
                ),
                const SizedBox(width: 4),
                const Icon(Iconsax.arrow_right_1_linear, size: 18),
                const SizedBox(width: 4),
                Text(
                  widget.swapHistory.source.faName,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(width: 4),
                CustomCachedNetworkImage(
                  width: 20,
                  height: 20,
                  imageUrl: widget.swapHistory.source.logo,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RowColumnItemSection(
            title: 'swap_volume'.tr,
            needDivider: false,
            value: Row(
              mainAxisAlignment: .end,
              children: [
                Text(
                  '${swapController.changeAmountValue(widget.swapHistory.destination.amount)} ${widget.swapHistory.destination.token}',
                  style: valueTextStyle,
                ),
                const SizedBox(width: 4),
                const Icon(Iconsax.arrow_right_1_linear, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${swapController.changeAmountValue(widget.swapHistory.source.amount)} ${widget.swapHistory.source.token}',
                  style: valueTextStyle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RowColumnItemSection(
            title: 'swap_rate'.tr,
            needDivider: false,
            value: Row(
              mainAxisAlignment: .end,
              children: [
                Text(
                  '${swapController.changeAmountValue(widget.swapHistory.exchangeRate)} ${widget.swapHistory.destination.token}',
                  style: valueTextStyle,
                ),
                const SizedBox(width: 4),
                const Icon(Icons.drag_handle_sharp, size: 18),
                const SizedBox(width: 4),
                RichText(
                  textAlign: .start,
                  textDirection: .ltr,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${widget.swapHistory.source.token} ',
                        style: valueTextStyle,
                      ),
                      TextSpan(
                        text: TextsController().convertDigitsByLocale('1'),
                        style: valueTextStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RowColumnItemSection(
            title: 'transaction_id'.tr,
            needDivider: false,
            needCopy: true,
            value: Text(
              TextsController().convertDigitsByLocale(
                widget.swapHistory.referenceId.toString(),
              ),
              style: valueTextStyle,
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 0, color: theme.colorScheme.secondaryContainer),
          RowColumnItemSection(
            title: 'swap_details'.tr,
            needDivider: false,
            value: TextButton(
              style: buttonStyle,
              onPressed: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.swapHistoryDetailsScreen,
                  extra: {'source': AppNavigator.getCurrentUrl()},
                  pathParameters: {'id': widget.swapHistory.referenceId},
                );
              },
              child: Text(
                'details'.tr,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
