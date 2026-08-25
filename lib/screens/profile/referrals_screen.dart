// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/iconsax.dart';
import '/../controllers/profile/profile_controller.dart';
import '/../controllers/profile/referrals_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert_type.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/alert_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/alert/custom_alert.dart';
import '/../widgets/collapsing_appbar/sliver_app_bar_delegate.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/profile/referral/appbar/referral_invite_detail_section.dart';
import '/../widgets/profile/referral/appbar/referral_qr_code_section.dart';
import '/../widgets/profile/referral/appbar/referral_withdraw_section.dart';
import '/../widgets/profile/referral/create_referral_code_section.dart';
import '/../widgets/profile/referral/income/referral_income_list.dart';
import '/../widgets/profile/referral/invited/referral_invited_user_list.dart';

class ReferralsScreen extends StatefulWidget {
  final String? source;

  const ReferralsScreen({super.key, this.source});

  @override
  State<ReferralsScreen> createState() => _ReferralsScreenState();
}

class _ReferralsScreenState extends State<ReferralsScreen>
    with SingleTickerProviderStateMixin {
  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  ReferralController referralController = Get.put(
    ReferralController(),
    tag: AllControllersKey.referralControllerKey,
  );

  ScrollController scrollController = ScrollController();

  bool hasAlertDismissed = false;

  bool showSendCodeScreen = false;
  bool isTotalInviteLoading = false;
  bool isReferralsCodeFailed = false;
  bool isReferralsCodeLoading = false;
  bool isWithdrawableSumLoading = false;
  bool isCreateReferralCodeLoading = false;

  num totalInvited = 0;
  String referralCode = '';

  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await _fetchProfileIdentityInfo();
    });
    super.initState();
  }

  @override
  void dispose() {
    tabController.dispose();
    referralController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfileIdentityInfo() async {
    setState(() {
      isReferralsCodeLoading = true;
    });
    await profileController.getProfileIdentityInfo();

    if (profileController.identityInfo != null) {
      setState(() {
        isReferralsCodeFailed = false;
      });
      if (profileController.identityInfo!.referralCode != null &&
          profileController.identityInfo!.referralCode != '') {
        //user has referral code
        referralCode = profileController.identityInfo?.referralCode ?? '';

        await _fetchReferralSumAndMonthlyValues();
      } else {
        setState(() {
          showSendCodeScreen = true;
        });
      }
    } else {
      setState(() {
        isReferralsCodeFailed = true;
      });
    }
    setState(() {
      isReferralsCodeLoading = false;
    });
  }

  Future<void> _fetchReferralSumAndMonthlyValues() async {
    //fetch sum
    setState(() {
      isWithdrawableSumLoading = true;
    });
    await referralController.getReferralSum();
    setState(() {
      isWithdrawableSumLoading = false;
    });

    //fetch monthly values
    setState(() {
      isTotalInviteLoading = true;
    });
    await referralController.getMonthlyReferral();

    //total invited user
    totalInvited = referralController.monthlyReferrals.length;
    setState(() {
      isTotalInviteLoading = false;
    });
  }

  Future<void> _fetchReferralCode() async {
    setState(() {
      isCreateReferralCodeLoading = true;
    });
    await referralController.getReferralCode();

    //fill referral code
    referralCode = referralController.referralCode;

    setState(() {
      isCreateReferralCodeLoading = false;
      showSendCodeScreen = false;
    });
  }

  Widget _waitingForSettlementAlert() {
    return Column(
      children: [
        const SizedBox(height: 20),
        CustomAlert(
          alertType: AlertType(
            type: AlertTypes.information,
            alertTitle: 'notification'.tr,
            alertDesc: "wait_for_settle_price_desc".trParams({
              'waitForSettlePrice': TextsController()
                  .convertDigitsByLocale(
                    referralController.totalReferralIncome.waitingForSettlement
                        .toToman()
                        .seRagham(),
                  )
                  .seRagham(),
            }),
            button: null,
          ),
          needIcon: false,
          needTitle: false,
          padding: EdgeInsets.zero,
          isDismissible: true,
          onDismiss: () {
            setState(() {
              hasAlertDismissed = true;
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarBottomDivider: true,
      appBarText: 'earn_money_from_iranexchange'.tr,
      appBarCenterTitle: false,
      appBarBottomLoading:
          isCreateReferralCodeLoading || isReferralsCodeLoading,
      appBarBottomRxLoading: referralController.isSettlementLoading,
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? "/${RoutesName.profileScreen}");
      },
      appBarBackgroundColor: theme.colorScheme.primary.withValues(alpha: 0.05),
      isSafeAreaBottom: showSendCodeScreen,
      bottomSheet: showSendCodeScreen
          ? FilledButton(
              style: buttonStyle,
              onPressed: isCreateReferralCodeLoading
                  ? null
                  : () async {
                      await _fetchReferralCode();
                      await _fetchReferralSumAndMonthlyValues();
                    },
              child: Text('create_referral_code'.tr),
            )
          : null,
      isContentFailed: isReferralsCodeFailed,
      errorBuilder: (BuildContext context) =>
          CustomErrorWidget(onRetry: _fetchProfileIdentityInfo),
      bodyBuilder: (BuildContext context) => showSendCodeScreen
          ? const CreateReferralCodeSection()
          : NestedScrollView(
              controller: scrollController,
              headerSliverBuilder:
                  (BuildContext context, bool innerBoxIsScrolled) {
                    return <Widget>[
                      SliverToBoxAdapter(
                        child: Container(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.05,
                          ),
                          padding: globalMargin * 5,
                          child: Column(
                            children: [
                              if (referralController
                                          .totalReferralIncome
                                          .waitingForSettlement !=
                                      0 &&
                                  !hasAlertDismissed) ...[
                                _waitingForSettlementAlert(),
                              ],
                              const SizedBox(height: 20),
                              ReferralWithdrawSection(
                                isTotalInviteLoading: isTotalInviteLoading,
                                isWithdrawableSumLoading:
                                    isWithdrawableSumLoading,
                              ),
                              const SizedBox(height: 12),
                              ReferralQrCodeSection(referralCode: referralCode),
                              const SizedBox(height: 12),
                              ReferralInviteDetailSection(
                                totalInvited: totalInvited,
                                isTotalInviteLoading: isTotalInviteLoading,
                                isWithdrawableSumLoading:
                                    isWithdrawableSumLoading,
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      if (!showSendCodeScreen)
                        SliverPersistentHeader(
                          pinned: true,
                          floating: false,
                          delegate: SliverAppBarDelegate(
                            color: theme.colorScheme.surface,
                            tabBar: TabBar(
                              dividerColor: theme.colorScheme.surface,
                              indicatorColor: theme.colorScheme.primary,
                              indicatorSize: TabBarIndicatorSize.tab,
                              controller: tabController,
                              unselectedLabelStyle: theme.textTheme.labelLarge,
                              overlayColor: WidgetStateProperty.all(
                                Colors.transparent,
                              ),
                              tabs: [
                                Tab(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Iconsax.profile_2user_linear,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'invited'.tr,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                    ],
                                  ),
                                ),
                                Tab(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Iconsax.wallet_money_linear,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'incomes'.tr,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ];
                  },
              body: !showSendCodeScreen
                  ? TabBarView(
                      controller: tabController,
                      children: const [
                        ReferralInvitedUserList(),
                        ReferralIncomeList(),
                      ],
                    )
                  : const SizedBox(),
            ),
    );
  }
}
