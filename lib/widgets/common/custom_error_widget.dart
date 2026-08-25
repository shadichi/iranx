// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '../../res/iconsax.dart';

class CustomErrorWidget extends StatelessWidget {
  final VoidCallback onRetry;
  final bool ignoreHeightParameter;

  final double height;

  const CustomErrorWidget({
    super.key,
    required this.onRetry,
    this.ignoreHeightParameter = true,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);
    var height = SizeController().getHeightOfScreen(context);

    return SizedBox(
      width: width,
      height: ignoreHeightParameter ? height : this.height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('error_occurred'.tr, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Iconsax.refresh_linear),
            label: Text('try_again'.tr),
          ),
        ],
      ),
    );
  }
}
