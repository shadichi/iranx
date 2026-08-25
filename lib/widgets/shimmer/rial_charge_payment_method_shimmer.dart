// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/base/custom_shimmer.dart';

class RialChargePaymentMethodShimmer extends StatefulWidget {
  const RialChargePaymentMethodShimmer({super.key});

  @override
  State<RialChargePaymentMethodShimmer> createState() =>
      _RialChargePaymentMethodShimmerState();
}

class _RialChargePaymentMethodShimmerState
    extends State<RialChargePaymentMethodShimmer> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomShimmer(
      child: CustomListShimmer(
        itemCount: 3,
        listItem: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            borderRadius: globalBorderRadius * 2,
          ),
          margin: globalMargin * 4,
          child: Column(
            children: [
              const SizedBox(height: 13),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 18,
                            width: 110,
                            margin: globalMargin * 4,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: globalBorderRadius * 1.5,
                            ),
                          ),
                          Container(
                            height: 15,
                            width: 70,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: globalBorderRadius * 1.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 15,
                        width: 140,
                        margin: globalMargin * 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: globalBorderRadius * 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 13),
            ],
          ),
        ),
      ),
    );
  }
}
