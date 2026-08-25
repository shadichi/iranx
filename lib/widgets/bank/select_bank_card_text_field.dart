// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/authentication/auth_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../res/common/button_style.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../shimmer/bank_card_shimmer.dart';
import '../textfield/custom_text_field.dart';
import '/../controllers/bank_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../res/all_banks.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/mini_custom_error_widget.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import 'select_bank_card_modal.dart';

class SelectBankCardTextField extends StatefulWidget {
  final int selectedBankCardIndex;
  final Function(int) onSelectItemClicked;
  final BankController bankController;
  final EdgeInsets padding;
  final bool showOnlyVerified;
  final bool needToSetDefaultBankCardAsSelected;
  final bool needToSetSelectedCarsAsDefault;
  final String? labelText;
  final bool needMargin;
  final bool enabled;

  const SelectBankCardTextField({
    super.key,
    required this.selectedBankCardIndex,
    required this.onSelectItemClicked,
    required this.bankController,
    this.padding = EdgeInsets.zero,
    this.showOnlyVerified = true,
    this.needToSetDefaultBankCardAsSelected = false,
    this.needToSetSelectedCarsAsDefault = false,
    this.labelText,
    this.needMargin = true,
    this.enabled = true,
  });

  @override
  State<SelectBankCardTextField> createState() =>
      _SelectBankCardTextFieldState();
}

class _SelectBankCardTextFieldState extends State<SelectBankCardTextField> {
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  bool isLoading = false;
  bool errorWhileFetching = false;
  bool isInitValidator = true;

  bool isDefaultChoosingLoading = false;

  TextEditingController bankCardController = TextEditingController();

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchBankCards();
    });
  }

  Future<void> _fetchBankCards() async {
    if (!authController.isAuth) return;

    setState(() {
      isLoading = true;
      errorWhileFetching = false;
      widget.bankController.setHasNoVerifiedCard = false;
    });

    await widget.bankController.getBankCards().then((value) {
      if (value != null) {
        setState(() {
          widget.bankController.setHasNoVerifiedCard = !widget
              .bankController
              .bankCards
              .any((element) => element.isVerified);
          //filter only verified cards if needed
          if (widget.showOnlyVerified) {
            widget.bankController.bankCards.value = widget
                .bankController
                .bankCards
                .where((element) => element.isVerified)
                .toList();
          }

          setDefaultBankCardAsSelected();
        });

        if (widget.bankController.selectedBankCardIndex.value != -1) {
          bankCardController.text = TextsController().convertDigitsByLocale(
            widget
                .bankController
                .bankCards[widget.bankController.selectedBankCardIndex.value]
                .cardNumber
                .formatCardNumber(withSpace: false),
          );
          widget.onSelectItemClicked(
            widget.bankController.selectedBankCardIndex.value,
          );
        }
      } else {
        setState(() {
          errorWhileFetching = true;
        });
      }
      setState(() {
        isLoading = false;
      });
    });
  }

  void setDefaultBankCardAsSelected() {
    //do nothing if no need to set default bank card as selected
    if (!widget.needToSetDefaultBankCardAsSelected) return;

    for (int i = 0; i < widget.bankController.bankCards.length; i++) {
      if (widget.bankController.bankCards[i].isDefault) {
        widget.bankController.selectedBankCardIndex.value = i;
        return;
      }
    }
    widget.bankController.selectedBankCardIndex.value = -1;
  }

  String? bankCardValidator(String? value) {
    if (isInitValidator) return null;

    if (value == null || value.trim().isEmpty) {
      return 'please_select_card_number'.tr;
    }
    return null;
  }

  Future<void> setSelectedBankCardAsDefault(int index) async {
    //send request to send default bank card
    await widget.bankController.setCardAsDefault(
      widget.bankController.bankCards[index].id,
    );
    widget.bankController.isChangingDefaultBankCard.value = false;
  }

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);

    return Column(
      children: [
        !authController.isAuth
            ? SizedBox(
                height: 56,
                width: width,
                child: TextButton(
                  onPressed: () {
                    authController.navigateToAuthScreen(
                      context: context,
                      actionOnCloseLogin: (_) async => await _fetchBankCards(),
                    );
                  },
                  style: buttonStyle,
                  child: Text('login_to_account'.tr),
                ),
              )
            : isLoading
            ? Padding(
                padding: widget.padding,
                child: SizedBox(
                  height: 56,
                  width: width,
                  child: const CustomItemShimmer(item: BanksCardsShimmer()),
                ),
              )
            : errorWhileFetching
            ? SizedBox(
                height: 56,
                child: MiniCustomErrorWidget(
                  onRetry: () async => await _fetchBankCards(),
                ),
              )
            : Padding(
                padding: widget.padding,
                child: CustomTextField(
                  enabled: widget.enabled,
                  errorText: bankCardValidator(
                    bankCardController.text.toString(),
                  ),
                  labelText: widget.labelText ?? 'choose_bank_card'.tr,
                  parentContext: context,
                  controller: bankCardController,
                  readOnly: true,
                  keyboardType: TextInputType.none,
                  textAlign: TextAlign.end,
                  suffixIcon: const Icon(Iconsax.arrow_down_1_linear),
                  prefixIcon: _buildPrefixIcon,
                  onTap: () {
                    CustomModalBottomSheet(
                      bottomSheetModal: SelectBankCardModal(
                        onSelectItemClicked: (index) async {
                          if (widget.needToSetSelectedCarsAsDefault) {
                            await setSelectedBankCardAsDefault(index);
                          }
                          return widget.onSelectItemClicked(index);
                        },
                        bankController: widget.bankController,
                        bankCardController: bankCardController,
                        hasNoVerifiedCard:
                            widget.bankController.hasNoVerifiedCard.value,
                        fetchBankCards: () async => await _fetchBankCards(),
                      ),
                      actionOnCloseModal: (_) {
                        //init validator when modal is closed
                        setState(() {
                          isInitValidator = false;
                        });
                      },
                    ).openBottomSheet(context: context);
                  },
                ),
              ),
      ],
    );
  }

  Widget? get _buildPrefixIcon {
    if (widget.selectedBankCardIndex == -1) {
      return null;
    }

    var theme = Theme.of(context);

    return Opacity(
      opacity: !widget.enabled ? 0.5 : 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 12),
          SvgPicture.asset(
            getBankCompany(
                  widget
                      .bankController
                      .bankCards[widget.selectedBankCardIndex]
                      .bankName,
                )?.iconFile(context) ??
                "",
            width: 24,
            height: 24,
          ),
          const SizedBox(width: 8),
          Text(
            widget
                .bankController
                .bankCards[widget.selectedBankCardIndex]
                .bankName,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
