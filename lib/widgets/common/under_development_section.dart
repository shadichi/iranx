// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class UnderDevelopmentSection extends StatelessWidget {
  const UnderDevelopmentSection({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return SizedBox(
      height: 100,
      child: Center(
        child: Text(
          'under_development'.tr,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
