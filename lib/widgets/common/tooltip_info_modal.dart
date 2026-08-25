// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';

class TooltipInfoModal extends StatelessWidget {
  final String? title;
  final String? description;
  final List<Widget>? descriptions;
  final String? buttonText;

  const TooltipInfoModal({
    super.key,
    this.title,
    this.description,
    this.descriptions,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      padding: globalMargin * 4,
      children: [
        if (title != null) ...[
          Text(title!, style: theme.textTheme.titleMedium),
          const SizedBox(height: 24),
        ],
        if (description != null) ...[
          Text(
            description ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
        ...descriptions ?? [],
        const SizedBox(height: 24),
        FilledButton(
          style: buttonStyle,
          onPressed: AppNavigator.pop,
          child: Text(buttonText ?? 'understand'.tr),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
