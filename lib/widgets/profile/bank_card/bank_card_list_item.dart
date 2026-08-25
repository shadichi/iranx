// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/bank_controller.dart';
import '../../../controllers/utils/status_controller.dart';
import '../../../controllers/utils/text_controller.dart';
import '../../../res/enum/bank_menu_action.dart';
import '../../common/custom_status_section.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/bank/bank_card.dart';
import '/../res/iconsax.dart';

class BankCardListItem extends StatelessWidget {
  final BankCard bankCard;
  final Function? onTap;

  const BankCardListItem({
    super.key,
    required this.onTap,
    required this.bankCard,
  });

  PopupMenuItem<BankMenuAction> _popupMenuItem({
    required ThemeData theme,
    required String label,
    required BankMenuAction value,
  }) {
    return PopupMenuItem(
      height: 40,
      padding: globalMargin * 4,
      value: value,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Flexible(
                child: Text(
                  label.tr,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      width: width,
      padding: globalMargin * 6,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 2,
        color: bankCard.isVerified
            ? bankCard.isDefault
                  ? theme.colorScheme.primary
                  : theme.colorScheme.secondaryContainer
            : theme.colorScheme.surfaceContainer,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 23),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  bankCard.bankName.isNotEmpty
                      ? bankCard.bankName
                      : BankController()
                            .getBankInfo(bankCard.cardNumber)
                            .nameFa,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: bankCard.isDefault
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  if (bankCard.isDeny) ...[
                    CustomStatusSection(
                      status: StatusController().statusFinder('rejected'),
                    ),
                  ] else if (bankCard.isPending) ...[
                    CustomStatusSection(
                      status: StatusController().statusFinder('pending'),
                    ),
                  ],
                  if ((bankCard.isVerified && !bankCard.isDefault) ||
                      bankCard.isDeny) ...[
                    PopupMenuButton<BankMenuAction>(
                      tooltip: '',
                      padding: const EdgeInsets.all(0),
                      menuPadding: const EdgeInsets.all(0),
                      icon: Icon(
                        Iconsax.more_linear,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      constraints: const BoxConstraints(minWidth: 145),
                      onSelected: (BankMenuAction value) {
                        if (onTap != null) {
                          onTap!(value);
                        }
                      },
                      borderRadius: globalBorderRadius,
                      itemBuilder: (BuildContext context) => [
                        if (bankCard.isVerified && !bankCard.isDefault)
                          _popupMenuItem(
                            theme: theme,
                            label: 'select_as_default',
                            value: BankMenuAction.setDefault,
                          ),
                        if (bankCard.isDeny)
                          _popupMenuItem(
                            theme: theme,
                            label: 'edit',
                            value: BankMenuAction.edit,
                          ),
                      ],
                    ),
                  ],
                  if (bankCard.isVerified && bankCard.isDefault) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: globalBorderRadius * 2,
                      ),
                      padding: globalMargin * 2.25,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 2),
                          Text(
                            'default'.tr,
                            style: theme.textTheme.labelSmall!.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                textDirection: TextDirection.ltr,
                children: [
                  for (String cardNumberPart
                      in bankCard.cardNumber
                          .formatCardNumber(withSpace: false)
                          .split("-"))
                    Flexible(
                      child: Text(
                        cardNumberPart,
                        style: theme.textTheme.titleLarge!.copyWith(
                          color: bankCard.isVerified && bankCard.isDefault
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        textDirection: TextDirection.ltr,
                        overflow: TextOverflow.fade,
                        maxLines: 1,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bankCard.ownerName,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: bankCard.isVerified && bankCard.isDefault
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.start,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (bankCard.isDeny) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'rejected_due_to'.trParams({
                          'reason': bankCard.denyReason ?? '-',
                        }),
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ] else ...[
                const SizedBox(height: 21),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
