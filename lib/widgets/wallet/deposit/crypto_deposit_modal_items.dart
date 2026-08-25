// Flutter imports:
import 'package:flutter/material.dart';

class CryptoDepositModalItems extends StatelessWidget {
  final String stepText;
  final double height;
  final bool needVerticalLine;
  const CryptoDepositModalItems({
    super.key,
    required this.stepText,
    required this.height,
    required this.needVerticalLine,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 6),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              if (needVerticalLine)
                Expanded(
                  child: VerticalDivider(
                    color: theme.colorScheme.outlineVariant,
                    width: 1,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              stepText,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
