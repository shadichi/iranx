// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/shimmer/button_shimmer.dart';

class CalculatorShimmer extends StatefulWidget {
  const CalculatorShimmer({super.key});

  @override
  State<CalculatorShimmer> createState() => _CalculatorShimmerState();
}

class _CalculatorShimmerState extends State<CalculatorShimmer> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomItemShimmer(
      item: SizedBox(
        height: 370,
        width: width,
        child: Padding(
          padding: globalMarginAll * 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70,
                height: 20,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: width,
                height: 50,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: globalBorderRadius * 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: 100,
                height: 20,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: width,
                height: 50,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                width: width,
                height: 20,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: globalBorderRadius,
                ),
              ),
              const SizedBox(height: 8),
              const ButtonShimmer(),
            ],
          ),
        ),
      ),
    );
  }
}
