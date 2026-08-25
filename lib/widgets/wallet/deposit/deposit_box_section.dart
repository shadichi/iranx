// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';

class DepositBoxSection extends StatelessWidget {
  final String title;
  final List<Widget> values;

  const DepositBoxSection({
    super.key,
    required this.title,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      padding: globalMargin * 4,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius,
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ...values,
        ],
      ),
    );
  }
}
