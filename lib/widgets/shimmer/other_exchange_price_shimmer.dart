// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import 'base/custom_shimmer.dart';

class OtherExchangePriceShimmer extends StatelessWidget {
  const OtherExchangePriceShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return CustomShimmer(
      child: Container(
        width: width,
        decoration: BoxDecoration(
          borderRadius: globalBorderRadius,
          border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
        ),
        child: Column(
          children: [
            Container(
              height: 50,
              width: width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: globalBorderRadius.topLeft,
                  topRight: globalBorderRadius.topRight,
                ),
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            Container(
              width: width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: globalBorderRadius.bottomLeft,
                  bottomRight: globalBorderRadius.bottomRight,
                ),
              ),
              child: ListView.builder(
                itemCount: 5,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (BuildContext context, int index) {
                  return Column(
                    children: [
                      if (index == 0) const SizedBox(height: 8),
                      const SizedBox(height: 50),
                      if (index != 4) ...[
                        Divider(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
