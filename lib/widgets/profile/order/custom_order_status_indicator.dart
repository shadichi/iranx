// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../global_configs.dart';
import '/../models/status.dart';
import '/../res/enum/status_types.dart';
import '/../widgets/common/dotted_border.dart';

class CustomOrderStatusIndicator extends StatelessWidget {
  final List<Status> statuses;
  final int activeStatusIndex;

  const CustomOrderStatusIndicator({
    super.key,
    required this.statuses,
    required this.activeStatusIndex,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return DottedBorder(
      color: theme.colorScheme.primary,
      strokeWidth: 1.5,
      borderRadius: globalBorderRadius * 1.5,
      child: Padding(
        padding: globalMargin * 5,
        child: Column(
          children: [
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'status'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  statuses[activeStatusIndex].status.name.tr,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: (activeStatusIndex + 1) / statuses.length,
              borderRadius: globalBorderRadius,
            ),
            (statuses[activeStatusIndex].status != StatusFlags.canceled &&
                    statuses[activeStatusIndex].status !=
                        StatusFlags.finished &&
                    statuses.length > activeStatusIndex)
                ? Column(
                    children: [
                      const SizedBox(height: 12.5),
                      Row(
                        children: [
                          Text(
                            '${'next_step'.tr}:',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statuses[activeStatusIndex + 1].status.name.tr,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  )
                : const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
