// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../widgets/common/custom_cached_network_image.dart';

class HomePortfolioItem extends StatelessWidget {
  final bool needDivider;

  final String value;
  final String? icon;
  final String titleText;

  const HomePortfolioItem({
    super.key,
    this.icon,
    required this.value,
    required this.titleText,
    this.needDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  if (icon == null) ...[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primaryContainer,
                      ),
                      child: Padding(
                        padding: globalMarginAll,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                'toman'.tr,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontSize: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        const SizedBox(width: 2),
                        CustomCachedNetworkImage(
                          width: 30,
                          height: 30,
                          fit: BoxFit.contain,
                          imageUrl: icon ?? "",
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      titleText,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w300,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w300,
                ),
                textDirection: TextsController().getDirectionByLocale(),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        if (needDivider) ...[
          const SizedBox(height: 16),
          Divider(height: 1, color: theme.colorScheme.secondaryContainer),
        ],
      ],
    );
  }
}
