// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:shimmer/shimmer.dart';

// Project imports:
import '../../../controllers/utils/text_controller.dart';

class CustomShimmer extends StatelessWidget {
  final Widget child;

  const CustomShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Shimmer.fromColors(
      baseColor: theme.colorScheme.surfaceContainerHighest,
      direction: TextsController().getReverseShimmerDirectionByLocale(),
      highlightColor: theme.colorScheme.surface,
      enabled: true,
      child: child,
    );
  }
}
