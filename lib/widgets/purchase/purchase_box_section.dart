// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';

class PurchaseBoxSection extends StatelessWidget {
  final String? title;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final List<Widget> children;
  final BorderRadius? borderRadius;

  const PurchaseBoxSection({
    super.key,
    this.title,
    this.padding,
    this.margin,
    this.borderRadius,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      margin: margin ?? globalMargin * 4,
      padding: padding ?? globalMargin * 6,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? globalBorderRadius,
        color: theme.colorScheme.surfaceContainerLowest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          if (title != null) ...[
            Text(
              title ?? '',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
          ],
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: children.length,
            itemBuilder: (BuildContext context, int index) {
              return children[index];
            },
          ),
        ],
      ),
    );
  }
}
