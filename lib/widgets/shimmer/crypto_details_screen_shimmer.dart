// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import 'button_shimmer.dart';

class CryptoDetailsScreenShimmer extends StatelessWidget {
  const CryptoDetailsScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return SafeArea(
      child: CustomItemShimmer(
        item: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: globalMargin * 5,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 18),
                      Container(
                        height: 30,
                        width: 150,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 2,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: globalBorderRadius * 2,
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: globalBorderRadius * 2,
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        height: 30,
                        width: 110,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 2,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 48,
                        width: width,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 2,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: globalMargin * 5,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(children: [Expanded(child: ButtonShimmer())]),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
