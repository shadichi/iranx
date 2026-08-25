// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/snack_bars.dart';
import '/../controllers/bank_controller.dart';
import '/../controllers/profile/profile_controller.dart';
import '/../global_configs.dart';
import '/../models/bank/bank_card.dart';
import '/../res/assets.dart';
import '/../res/enum/bank_menu_action.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/profile/add_new_bank_card_screen.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/profile/bank_card/bank_card_list_item.dart';
import '/../widgets/shimmer/bank_cards_screen_shimmer.dart';

class BankCardsScreen extends StatefulWidget {
  final String? source;

  const BankCardsScreen({super.key, this.source});

  @override
  State<BankCardsScreen> createState() => _BankCardsScreenState();
}

class _BankCardsScreenState extends State<BankCardsScreen> {
  BankController bankController = BankController();

  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  bool isLoading = true;
  bool isDefaultLoading = false;

  List<BankCard>? bankCards;

  Future<void> _getBankCards() async {
    setState(() {
      isLoading = true;
      bankCards = null;
    });
    await bankController.getBankCards().then((value) {
      if (value != null) {
        bankCards = value;
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: bankController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });
    _setDefaultAsTop();
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _setDefaultBankCard(BankCard bank) async {
    setState(() {
      isDefaultLoading = true;
    });
    await bankController.setCardAsDefault(bank.id).then((isSuccess) async {
      if (isSuccess) {
        showSnackBar(
          title: 'success'.tr,
          message: bankController.apiMessage,
          type: SnackBarType.success,
        );

        await _getBankCards();
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: bankController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });

    setState(() {
      isDefaultLoading = false;
    });
  }

  void _setDefaultAsTop() {
    if (bankCards?.isNotEmpty ?? false) {
      final BankCard card = bankCards!
          .where((element) => element.isDefault)
          .first;
      bankCards!.remove(card);
      bankCards!.insert(0, card);
    }
  }

  Future<void> _navigateToAddBankCardScreen({BankCard? bankCard}) async {
    AppNavigator.push(
      id: RoutesName.addNewBankCardScreen,
      page: AddNewBankCardScreen(
        isEdit: bankCard != null,
        cardId: bankCard?.id ?? '',
        bankName: bankCard?.bankName ?? '',
        cardNumber: bankCard?.cardNumber ?? '',
        shebaNumber: bankCard?.shebaNumber ?? '',
      ),
    ).then((value) async {
      if (value != null && value) await _getBankCards();
    });
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(
      (_) async => await _getBankCards(),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      backgroundColor: theme.colorScheme.surface,
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? "/${RoutesName.profileScreen}");
      },
      appBarBottomLoading: isDefaultLoading,
      appBarText: 'bank_cards'.tr,
      appBarBottomDivider: true,
      appBarActions: isLoading
          ? null
          : [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: globalMarginAll * 2.4,
                    onPressed: _navigateToAddBankCardScreen,
                    icon: Icon(
                      Iconsax.add_circle_linear,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ],
      isContentLoading: isLoading,
      isContentFailed: bankCards == null,
      isSafeAreaBottom: false,
      onRefresh: () async => await _getBankCards(),
      loadingBuilder: (BuildContext context) => const BankCardsScreenShimmer(),
      errorBuilder: (BuildContext context) =>
          CustomErrorWidget(onRetry: () async => _getBankCards()),
      isNoContentToShow: bankCards?.isEmpty ?? true,
      noContentToShowBuilder: (BuildContext context) => CustomNoItemSection(
        buttonText: 'add_new_card'.tr,
        text: 'not_add_bank_card_yet'.tr,
        svg: Get.find<AssetsController>(
          tag: AllControllersKey.assetsControllerKey,
        ).getAsset(Assets.of(context).images.svgs.undraw_mobile_pay_svg),
        buttonOnTap: () async => await _navigateToAddBankCardScreen(),
      ),
      bodyBuilder: (BuildContext context) => Padding(
        padding: globalMargin * 4,
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: (bankCards?.length ?? 0),
                separatorBuilder: (BuildContext context, int index) {
                  return const SizedBox(height: 16);
                },
                itemBuilder: (BuildContext context, int index) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (index == 0) const SizedBox(height: 16),
                      BankCardListItem(
                        bankCard: bankCards![index],
                        onTap: isDefaultLoading
                            ? null
                            : (BankMenuAction bankMenuAction) {
                                switch (bankMenuAction) {
                                  case BankMenuAction.edit:
                                    _navigateToAddBankCardScreen(
                                      bankCard: bankCards![index],
                                    );
                                    break;
                                  case BankMenuAction.setDefault:
                                    _setDefaultBankCard(bankCards![index]);
                                    break;
                                }
                              },
                      ),
                      if (index == (bankCards?.length ?? 0) - 1)
                        const SizedBox(height: 100),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
