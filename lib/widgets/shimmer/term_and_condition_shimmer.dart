// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import 'base/custom_list_shimmer.dart';

class TermAndConditionShimmer extends StatelessWidget {
  const TermAndConditionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Column(
      children: [
        const SizedBox(height: 24),
        CustomListShimmer(
          listItem: Column(
            children: [
              Container(
                width: width,
                height: 50,
                margin: globalMargin * 5,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
              const SizedBox(height: 8),
            ],
          ),
          itemCount: 5,
        ),
      ],
    );
  }
}
