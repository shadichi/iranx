// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_wallet.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/profile/crypto_wallet/delete_crypto_wallet_modal.dart';

class CryptoWalletItem extends StatelessWidget {
  final CryptoWallet cryptoWallet;
  final Future<void> Function()? deleteWallet;
  final Function? onSelected;

  final CryptoCalculatorController cryptoCalculatorController;

  CryptoWalletItem({
    super.key,
    required this.cryptoWallet,
    this.deleteWallet,
    this.onSelected,
  }) : cryptoCalculatorController = Get.find(
         tag: AllControllersKey.cryptoCalculatorControllerKey,
       );

  Map<String, dynamic> getBorderColor(ThemeData theme) {
    return {
      'first_part': onSelected != null
          ? cryptoWallet.address ==
                    cryptoCalculatorController
                        .walletAddressTextEditingController
                        .text
                ? theme.colorScheme.primary
                : theme.colorScheme.secondaryContainer
          : theme.colorScheme.secondaryContainer,
      'second_part': theme.colorScheme.primary.withValues(
        alpha: onSelected != null
            ? cryptoWallet.address ==
                      cryptoCalculatorController
                          .walletAddressTextEditingController
                          .text
                  ? null
                  : 0.11
            : 0.11,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    final bool isSelectable = onSelected != null;

    return InkWell(
      borderRadius: globalBorderRadius * 2,
      onTap: () => onSelected?.call(),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              border: Border(
                top: BorderSide(color: getBorderColor(theme)['first_part']),
                left: BorderSide(color: getBorderColor(theme)['first_part']),
                right: BorderSide(color: getBorderColor(theme)['first_part']),
              ),
              color: theme.colorScheme.surfaceContainerLowest,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isSelectable) ...[
                      const SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: IgnorePointer(
                              ignoring: true,
                              child: Radio<String>(
                                value: cryptoWallet.address,
                                visualDensity: VisualDensity.compact,
                                fillColor: WidgetStateProperty.resolveWith((
                                  states,
                                ) {
                                  if (states.contains(WidgetState.selected)) {
                                    return theme.colorScheme.primary;
                                  }
                                  return theme.colorScheme.outlineVariant;
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              if (!isSelectable) const SizedBox(width: 24),
                              Expanded(
                                child: Text(
                                  cryptoWallet.title,
                                  style: theme.textTheme.labelLarge!.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  textAlign: TextAlign.start,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              if (!isSelectable)
                                IconButton(
                                  iconSize: 16,
                                  visualDensity: const VisualDensity(
                                    horizontal: -4.0,
                                    vertical: -4.0,
                                  ),
                                  onPressed: () {
                                    if (deleteWallet != null) {
                                      CustomModalBottomSheet(
                                        bottomSheetModal:
                                            DeleteCryptoWalletModal(
                                              deleteWallet: () async {
                                                await deleteWallet!();
                                              },
                                            ),
                                      ).openBottomSheet(context: context);
                                    }
                                  },
                                  icon: Icon(
                                    Iconsax.trash_linear,
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                              const SizedBox(width: 12),
                            ],
                          ),
                          const SizedBox(height: 2.5),
                          InkWell(
                            onTap: isSelectable
                                ? null
                                : () {
                                    TextsController().copyTextToClipboard(
                                      cryptoWallet.address,
                                      context: context,
                                    );
                                  },
                            child: Row(
                              children: [
                                if (!isSelectable) const SizedBox(width: 24),
                                Flexible(
                                  child: Text(
                                    cryptoWallet.address
                                        .replaceMiddleWithStars(),
                                    style: theme.textTheme.bodyMedium!.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.fade,
                                  ),
                                ),
                                IconButton(
                                  iconSize: 15,
                                  visualDensity: const VisualDensity(
                                    horizontal: -2.25,
                                    vertical: -2.25,
                                  ),
                                  onPressed: () {
                                    TextsController().copyTextToClipboard(
                                      cryptoWallet.address,
                                      context: context,
                                    );
                                  },
                                  icon: Icon(
                                    Iconsax.copy_linear,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2.5),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(color: theme.colorScheme.secondaryContainer, height: 1),
              ],
            ),
          ),
          Container(
            width: width,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              color: theme.colorScheme.primary.withValues(alpha: 0.11),
              border: Border(
                bottom: BorderSide(color: getBorderColor(theme)['second_part']),
                left: BorderSide(color: getBorderColor(theme)['second_part']),
                right: BorderSide(color: getBorderColor(theme)['second_part']),
              ),
            ),
            child: InkWell(
              onTap: cryptoWallet.memoTag != null && !isSelectable
                  ? () {
                      TextsController().copyTextToClipboard(
                        cryptoWallet.memoTag!,
                        context: context,
                      );
                    }
                  : null,
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 3.5),
                  Row(
                    children: [
                      const SizedBox(width: 24),
                      Text(
                        'tag_or_memo'.tr,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: cryptoWallet.memoTag != null ? 0 : 1.5,
                          ),
                          child: Text(
                            cryptoWallet.memoTag != null
                                ? cryptoWallet.memoTag!
                                : '-',
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                          ),
                        ),
                      ),
                      if (cryptoWallet.memoTag != null) ...[
                        IconButton(
                          iconSize: 15,
                          visualDensity: const VisualDensity(
                            horizontal: -3.75,
                            vertical: -3.75,
                          ),
                          onPressed: () {
                            TextsController().copyTextToClipboard(
                              cryptoWallet.memoTag!,
                              context: context,
                            );
                          },
                          icon: Icon(
                            Iconsax.copy_linear,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 19),
                      ] else
                        const SizedBox(width: 24),
                    ],
                  ),
                  const SizedBox(height: 3.5),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
