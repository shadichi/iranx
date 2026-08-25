// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../common/custom_translation_parser.dart';
import '/../res/iconsax.dart';

class WarningRowItem extends StatelessWidget {
  final String title;
  final bool isWarning;
  final bool isBoldText;

  const WarningRowItem({
    super.key,
    required this.title,
    this.isWarning = true,
    this.isBoldText = false,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            const SizedBox(height: 4),
            if (isWarning) ...[
              Icon(
                size: 16,
                Iconsax.info_circle_bold,
                color: theme.colorScheme.tertiary,
              ),
            ] else ...[
              Icon(
                size: 16,
                Iconsax.tick_circle_bold,
                color: theme.colorScheme.primary,
              ),
            ],
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: isBoldText
              ? CustomTranslationParser(
                  message: title,
                  textStyle: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.8,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                )
              : Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.8,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
        ),
      ],
    );
  }
}
