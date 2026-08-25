// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';

class DepositMenuItem extends StatefulWidget {
  final String title;
  final String subTitle;
  final String description;
  final GestureTapCallback? onTap;

  const DepositMenuItem({
    super.key,
    this.onTap,
    required this.title,
    required this.subTitle,
    required this.description,
  });

  @override
  State<DepositMenuItem> createState() => _DepositMenuItemState();
}

class _DepositMenuItemState extends State<DepositMenuItem> {
  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Container(
          margin: globalMargin * 4,
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.primaryContainer),
            borderRadius: globalBorderRadius * 2,
            color: theme.colorScheme.surfaceContainerLowest,
          ),
          child: InkWell(
            onTap: () {
              if (widget.onTap != null) {
                widget.onTap!();
              }
            },
            child: Column(
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: globalMargin * 4,
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${widget.title}    ',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                TextSpan(
                                  text:
                                      "(${TextsController().convertDigitsByLocale(widget.description)})",
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            TextsController().convertDigitsByLocale(
                              widget.subTitle,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
