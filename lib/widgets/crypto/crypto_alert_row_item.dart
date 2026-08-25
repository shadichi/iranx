// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../res/iconsax.dart';

class CryptoAlertRowItem extends StatelessWidget {
  final String text;

  const CryptoAlertRowItem({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 4),
                Icon(
                  Iconsax.tick_circle_bold,
                  color: theme.colorScheme.primary,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.start,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}
