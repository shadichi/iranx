// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/home/dashboard_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import 'base/custom_shimmer.dart';

class HomeHeaderSectionShimmer extends StatelessWidget {
  const HomeHeaderSectionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomShimmer(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            height: DashboardController.fixedDashBoardSliderHeight,
            width: SizeController().getWidthOfScreen(context),
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 2,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            margin: globalMargin * 4,
          ),
        ],
      ),
    );
  }
}
