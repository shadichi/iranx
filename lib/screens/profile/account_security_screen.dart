// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/session_controller.dart';
import '../../controllers/profile/totp_controller.dart';
import '../../res/common/color_scheme_finder.dart';
import '../../widgets/collapsing_appbar/sliver_app_bar_delegate.dart';
import '../../widgets/profile/sessions/sessions_list_section.dart';
import '../../widgets/profile/totp/totp_section.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_scaffold.dart';

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen>
    with SingleTickerProviderStateMixin {
  TotpController totpController = Get.find(
    tag: AllControllersKey.totpControllerKey,
  );

  SessionController sessionController = Get.put(
    SessionController(),
    tag: AllControllersKey.sessionControllerKey,
  );

  num selectedTabIndex = 0;

  late TabController tabController;

  @override
  void initState() {
    super.initState();

    //Init tab controller
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  dispose() {
    // Reset all variables
    totpController.resetAllVariables();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomScaffold(
      isSafeAreaBottom: false,
      appBarCenterTitle: true,
      appBarBottomDivider: true,
      appBarText: 'account_security'.tr,
      appBarBottomRxLoading: sessionController.isTerminateLoading,
      bodyBuilder: (BuildContext context) {
        return Padding(
          padding: globalMargin * 4,
          child: NestedScrollView(
            headerSliverBuilder:
                (BuildContext context, bool innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: TotpSection(totpController: totpController),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 12)),
                    SliverPersistentHeader(
                      pinned: false,
                      floating: false,
                      delegate: SliverAppBarDelegate(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topLeft: globalBorderRadius.topRight * 2,
                              topRight: globalBorderRadius.topRight * 2,
                            ),
                            color: Color.alphaBlend(
                              theme.colorScheme.primary.withValues(alpha: 0.03),
                              theme.colorScheme.surface,
                            ),
                          ),
                          child: TabBar(
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                            onTap: (index) {
                              setState(() => selectedTabIndex = index);
                            },
                            controller: tabController,
                            unselectedLabelStyle: theme.textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: theme.colorScheme.secondary,
                                ),
                            labelStyle: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            dividerColor: ColorSchemeFinder()
                                .customColorsFinder()
                                .secondaryContainerVariant,
                            indicatorSize: TabBarIndicatorSize.label,
                            tabs: [
                              Tab(child: Text('login_history'.tr)),
                              Tab(child: Text('active_devices'.tr)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ];
                },
            body: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.03),
              ),
              child: selectedTabIndex == 0
                  ? const SessionsListSection(
                      key: ValueKey(false),
                      isActiveSession: false,
                    )
                  : const SessionsListSection(
                      key: ValueKey(true),
                      isActiveSession: true,
                    ),
            ),
          ),
        );
      },
    );
  }
}
