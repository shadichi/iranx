// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/wallet/wallet_details.dart';
import '/../res/iconsax.dart';
import '/../widgets/common/custom_cached_network_image.dart';

class WalletListItem extends StatefulWidget {
  final bool isRial;
  final WalletDetails walletDetails;

  const WalletListItem({
    super.key,
    this.isRial = false,
    required this.walletDetails,
  });

  @override
  State<WalletListItem> createState() => _WalletListItemState();
}

class _WalletListItemState extends State<WalletListItem> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Container(
          margin: globalMargin * 4,
          decoration: BoxDecoration(
            borderRadius: globalBorderRadius * 2,
            color: theme.colorScheme.primary.withValues(alpha: 0.05),
          ),
          child: InkWell(
            onTap: () {
              AppNavigator.goNamed(
                routeName: RoutesName.walletTransactionScreen,
                queryParameters: {'symbol': widget.walletDetails.symbol},
              );
            },
            borderRadius: globalBorderRadius * 2,
            splashColor: theme.colorScheme.primary.withValues(alpha: 0.08),
            highlightColor: theme.colorScheme.primary.withValues(alpha: 0.08),
            child: Padding(
              padding: globalMarginAll * 4,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          !widget.isRial || widget.walletDetails.logo.isEmpty
                              ? SizedBox(
                                  width: 45,
                                  height: 45,
                                  child: ClipRRect(
                                    borderRadius: globalBorderRadius * 25,
                                    child: CustomCachedNetworkImage(
                                      imageUrl: widget.walletDetails.logo,
                                    ),
                                  ),
                                )
                              : Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Padding(
                                    padding: globalMarginAll,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            widget.walletDetails.nameFa,
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSecondaryContainer,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.walletDetails.nameFa,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                widget.walletDetails.symbol,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              !widget.isRial
                                  ? '${TextsController().convertDigitsByLocale(widget.walletDetails.qty.toString().seRagham())} ${widget.walletDetails.nameFa}'
                                        ""
                                  : '${TextsController().convertDigitsByLocale(widget.walletDetails.price.toToman(maxDigits: 0)).seRagham()} ${widget.walletDetails.nameFa}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                              textAlign: TextAlign.end,
                            ),
                            if (!widget.isRial) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${TextsController().convertDigitsByLocale(widget.walletDetails.price.toToman(maxDigits: 0)).seRagham()} ${'toman'.tr}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.secondary,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(
                    color: theme.colorScheme.secondaryContainer,
                    height: 1,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'wallet_details'.tr,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        size: 18,
                        Iconsax.arrow_left_2_linear,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
