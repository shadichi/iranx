// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import 'base/custom_item_shimmer.dart';

class ButtonShimmer extends StatelessWidget {
  const ButtonShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);
    return CustomItemShimmer(
      item: Container(
        width: width,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: globalBorderRadius * 1.5,
          color: theme.colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
