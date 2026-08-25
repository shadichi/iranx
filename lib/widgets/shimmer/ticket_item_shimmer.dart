// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '/../global_configs.dart';

class TicketItemShimmer extends StatelessWidget {
  const TicketItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 70,
                height: 30,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              Container(
                width: 100.0,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: 100.0,
            height: 20,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: width,
            height: 20,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
