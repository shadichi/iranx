// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../controllers/utils/size_controller.dart';
import 'base/custom_item_shimmer.dart';
import 'base/custom_list_shimmer.dart';

class FaqListShimmer extends StatefulWidget {
  final int itemCount;
  const FaqListShimmer({super.key, required this.itemCount});

  @override
  State<FaqListShimmer> createState() => _FaqListShimmerState();
}

class _FaqListShimmerState extends State<FaqListShimmer> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomItemShimmer(
          item: Container(
            width: 100,
            height: 25,
            decoration: BoxDecoration(
              borderRadius: globalBorderRadius * 1.5,
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
        const SizedBox(height: 8),
        CustomListShimmer(
          itemCount: widget.itemCount,
          scrollPhysics: const NeverScrollableScrollPhysics(),
          listItem: Column(
            children: [
              Container(
                width: width,
                height: 45,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius * 1.5,
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
