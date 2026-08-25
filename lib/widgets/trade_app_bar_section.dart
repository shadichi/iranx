// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../models/crypto/crypto.dart';
import '/../res/iconsax.dart';
import 'common/custom_cached_network_image.dart';

class TradeAppBarSection extends StatelessWidget {
  final Crypto crypto;
  final bool needBackButton;
  final Function()? onTap;

  const TradeAppBarSection({
    super.key,
    this.onTap,
    this.needBackButton = true,
    required this.crypto,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: needBackButton ? 0 : 24),
            CustomCachedNetworkImage(
              imageUrl: crypto.imageUrl,
              needAuth: false,
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${crypto.symbol} / ',
                                  style: theme.textTheme.labelLarge!.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                                TextSpan(
                                  text: crypto.name,
                                  style: theme.textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (onTap != null) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Iconsax.arrow_down_1_linear,
                            color: theme.colorScheme.outline,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      crypto.nameFa,
                      style: theme.textTheme.labelSmall!.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
