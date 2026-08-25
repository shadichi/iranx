// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';

class InvoiceScreenShimmer extends StatefulWidget {
  const InvoiceScreenShimmer({super.key});

  @override
  State<InvoiceScreenShimmer> createState() => _InvoiceScreenShimmerState();
}

class _InvoiceScreenShimmerState extends State<InvoiceScreenShimmer> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomItemShimmer(
      item: Padding(
        padding: globalMarginAll * 4,
        child: Column(
          children: [
            Container(
              width: width,
              height: 168,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: width,
              height: 168,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
