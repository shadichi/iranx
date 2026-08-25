// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/common/dotted_border.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';

class OrderDetailsShimmer extends StatefulWidget {
  const OrderDetailsShimmer({super.key});

  @override
  State<OrderDetailsShimmer> createState() => _OrderDetailsShimmerState();
}

class _OrderDetailsShimmerState extends State<OrderDetailsShimmer> {
  @override
  Widget build(BuildContext context) {
    var height = SizeController().getHeightOfScreen(context);
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);

    return CustomItemShimmer(
      item: SizedBox(
        width: width,
        height: height,
        child: SingleChildScrollView(
          child: Padding(
            padding: globalMargin * 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // order status
                DottedBorder(
                  color: theme.colorScheme.surfaceContainerHighest,
                  strokeWidth: 1.5,
                  borderRadius: globalBorderRadius * 1.5,
                  child: Padding(
                    padding: globalMargin * 5,
                    child: Column(
                      children: [
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              width: 50.0,
                              height: 20,
                              decoration: BoxDecoration(
                                borderRadius: globalBorderRadius * 1.5,
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 50.0,
                              height: 20,
                              decoration: BoxDecoration(
                                borderRadius: globalBorderRadius * 1.5,
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        LinearProgressIndicator(
                          value: 100,
                          borderRadius: globalBorderRadius,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // product
                Container(
                  width: width,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 2.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 12),
                // club score
                Container(
                  width: width,
                  height: 46,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: globalBorderRadius,
                  ),
                ),
                const SizedBox(height: 20),
                // order details
                Container(
                  width: 100.0,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: globalBorderRadius * 1.5,
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 100.0,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        width: 100.0,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 1.5,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 100.0,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        width: 100.0,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 1.5,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 100.0,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        width: 100.0,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: globalBorderRadius * 1.5,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // factor details
                Column(
                  children: [
                    Container(
                      width: 100,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
                Column(
                  children: List.generate(
                    2,
                    growable: false,
                    (index) => Column(
                      children: [
                        Container(
                          width: width,
                          height: 85,
                          decoration: BoxDecoration(
                            borderRadius: globalBorderRadius * 1.5,
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 100,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 10),
                    //show operatorDescriptionForCustomer if not null
                    Container(
                      width: width,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: width,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: width,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: globalBorderRadius * 1.5,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    //show medias image list if not empty
                    Column(
                      children: [
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              return Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  borderRadius: globalBorderRadius * 1.5,
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
