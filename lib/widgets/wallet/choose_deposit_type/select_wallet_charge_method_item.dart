// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../global_configs.dart';
import '/../res/iconsax.dart';

class SelectWalletChargeMethodItem extends StatelessWidget {
  final IconData icon;
  final String itemTitle;
  final String? itemSubTitle;
  final GestureTapCallback onTap;

  final bool hasDivider;

  const SelectWalletChargeMethodItem({
    super.key,
    required this.icon,
    required this.itemTitle,
    this.itemSubTitle,
    required this.onTap,
    this.hasDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return InkWell(
      onTap: () => onTap(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: itemSubTitle != null ? 12 : 20),
          Padding(
            padding: globalMargin * 4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: theme.colorScheme.outline, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              itemTitle,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (itemSubTitle != null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                itemSubTitle!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Iconsax.arrow_left_2_linear,
                  color: theme.colorScheme.outline,
                  size: 24,
                ),
              ],
            ),
          ),
          SizedBox(height: itemSubTitle != null ? 12 : 20),
          if (hasDivider)
            Divider(
              height: 0,
              thickness: 1,
              color: theme.colorScheme.onSecondaryContainer.withValues(
                alpha: 0.05,
              ),
            ),
        ],
      ),
    );
  }
}
