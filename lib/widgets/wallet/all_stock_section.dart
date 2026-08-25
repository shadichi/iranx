// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../common/snack_bars.dart';
import '/../res/enum/custom_snackbar_position.dart';

class AllStockSection extends StatelessWidget {
  final num balance;
  final VoidCallback onStockTap;
  final EdgeInsetsGeometry? padding;

  const AllStockSection({
    super.key,
    required this.balance,
    required this.onStockTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return InkWell(
      onTap: () {
        if (balance != 0) {
          // Handle on tap scenario
          onStockTap();
        } else {
          // User balance is zero
          showSnackBar(
            title: 'error'.tr,
            type: SnackBarType.fail,
            message: 'zero_balance_error'.tr,
          );
        }
      },
      borderRadius: globalBorderRadius,
      child: Padding(
        padding: padding ?? globalMargin * 4,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'all_stock'.tr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
