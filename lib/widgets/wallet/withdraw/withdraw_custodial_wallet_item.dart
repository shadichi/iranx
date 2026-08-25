// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../global_configs.dart';
import '/../models/wallet/active_custodial_wallet.dart';
import '/../widgets/common/custom_cached_network_image.dart';

class WithdrawCustodialWalletItem extends StatefulWidget {
  final ActiveCustodialWallet activeCustodialWallet;

  const WithdrawCustodialWalletItem({
    super.key,
    required this.activeCustodialWallet,
  });

  @override
  State<WithdrawCustodialWalletItem> createState() =>
      _WithdrawCustodialWalletItemState();
}

class _WithdrawCustodialWalletItemState
    extends State<WithdrawCustodialWalletItem> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: globalBorderRadius * 25,
            child: CustomCachedNetworkImage(
              imageUrl: widget.activeCustodialWallet.logo,
              width: 32,
              height: 32,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: widget.activeCustodialWallet.name,
                          style: theme.textTheme.titleSmall!.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          children: [
                            TextSpan(
                              text: ' / ',
                              style: theme.textTheme.labelLarge!.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                            TextSpan(
                              text: widget.activeCustodialWallet.symbol,
                              style: theme.textTheme.labelLarge!.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.activeCustodialWallet.faName,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: theme.colorScheme.outline,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
