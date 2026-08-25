// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '/../controllers/bank_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/bank/bank_card.dart';
import '/../models/bank/bank_company.dart';
import '/../res/all_banks.dart';
import '/../res/assets.dart';
import '/../screens/profile/add_new_bank_card_screen.dart';

class SelectBankCardModal extends StatefulWidget {
  final Function(int) onSelectItemClicked;
  final BankController bankController;
  final TextEditingController bankCardController;
  final bool needMargin;
  final bool hasNoVerifiedCard;
  final VoidCallback fetchBankCards;

  const SelectBankCardModal({
    super.key,
    required this.onSelectItemClicked,
    required this.bankController,
    required this.bankCardController,
    this.needMargin = true,
    required this.hasNoVerifiedCard,
    required this.fetchBankCards,
  });

  @override
  State<SelectBankCardModal> createState() => _SelectBankCardModalState();
}

class _SelectBankCardModalState extends State<SelectBankCardModal> {
  void navigateToAddCardScreen() {
    AppNavigator.push(
      id: RoutesName.addNewBankCardScreen,
      page: const AddNewBankCardScreen(),
    ).then((value) async {
      if (value is bool && value) {
        //close the modal
        AppNavigator.pop();
        //update the bank cards for newly added card
        widget.fetchBankCards();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius,
        color: theme.colorScheme.surface,
      ),
      margin: EdgeInsets.only(
        top: 4,
        left: widget.needMargin ? 16 : 0,
        right: widget.needMargin ? 16 : 0,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'select_the_card_number'.tr,
                style: theme.textTheme.titleMedium,
              ),
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () => navigateToAddCardScreen(),
                child: SizedBox(
                  height: 56,
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'add_bank_card'.tr,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Iconsax.add_linear,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (widget.bankController.bankCards.isEmpty)
            SizedBox(
              height: 56,
              child: Center(
                child: Text(
                  widget.hasNoVerifiedCard
                      ? 'has_no_verified_card'.tr
                      : 'not_add_bank_card_yet'.tr,
                ),
              ),
            ),
          ListView.builder(
            shrinkWrap: true,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: widget.bankController.bankCards.length,
            itemBuilder: (context, index) {
              final BankCompany? bankCompany = getBankCompany(
                widget.bankController.bankCards[index].bankName,
              );

              final BankCard bankCard = widget.bankController.bankCards[index];

              return InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: widget.bankController.bankCards[index].isVerified
                    ? () {
                        // Close modal
                        AppNavigator.pop();
                        widget.bankCardController.text = TextsController()
                            .convertDigitsByLocale(
                              bankCard.cardNumber.formatCardNumber(
                                withSpace: false,
                              ),
                            );
                        widget.onSelectItemClicked(index);
                      }
                    : null,
                child: Opacity(
                  opacity: bankCard.isVerified ? 1 : 0.5,
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (bankCompany != null)
                          SvgPicture.asset(
                            bankCompany.iconFile(context),
                            width: 25,
                            height: 25,
                            placeholderBuilder: (context) => Image.asset(
                              Get.find<AssetsController>(
                                tag: AllControllersKey.assetsControllerKey,
                              ).getAsset(Assets.of(context).images.default_png),
                              height: 25,
                              width: 25,
                            ),
                          ),
                        const SizedBox(width: 8),
                        Text(
                          bankCard.bankName,
                          style: theme.textTheme.bodySmall,
                        ),
                        Expanded(
                          child: Text(
                            TextsController().convertDigitsByLocale(
                              bankCard.cardNumber.formatCardNumber(),
                            ),
                            textDirection: TextsController()
                                .getReverseDirectionByLocale(),
                            style: theme.textTheme.bodyMedium!.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
