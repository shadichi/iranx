// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/scroll_controller_manager.dart';
import '../../controllers/utils/web_url_launcher_controller.dart';
import '../../models/alert/alert_type.dart';
import '../../res/common/static_vars.dart';
import '../../res/enum/alert_types.dart';
import '../../widgets/alert/custom_alert.dart';
import '../../widgets/crypto/crypto_tab_bar.dart';
import '/../controllers/crypto/crypto_search_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto_sort_type.dart';
import '/../res/enum/crypto_list_type.dart';
import '/../res/enum/crypto_sort_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/collapsing_appbar/custom_collapsing_appbar.dart';
import '/../widgets/crypto/custom_crypto_search_bar.dart';

class MarketBody extends StatefulWidget {
  final CryptoSortTypes? sortType;

  const MarketBody({super.key, this.sortType});

  @override
  State<MarketBody> createState() => MarketBodyState();
}

class MarketBodyState extends State<MarketBody>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  CryptoSearchController cryptoSearchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  ScrollControllerManager scrollControllerManager = Get.find(
    tag: AllControllersKey.scrollControllerManagerKey,
  );

  CryptoSortTypes selectedSortType = CryptoSortTypes.best_crypto;

  List<CryptoSortType> cryptoList = cryptoSortTypeList(
    params: CryptoSortTypeListParams(type: CryptoListType.market),
  );

  @override
  void initState() {
    tabController = TabController(length: cryptoList.length, vsync: this);

    setCurrentTab();
    super.initState();
  }

  void setCurrentTab() {
    // Set initial tab position if sortType is provided
    if (widget.sortType != null) {
      int index = cryptoList.indexWhere(
        (value) => value.sortType == widget.sortType,
      );
      if (index != -1) {
        tabController.animateTo(index);
      }
    }
  }

  // Survey for new crypto currency section
  Widget get surveySection {
    return Column(
      children: [
        const SizedBox(height: 8),
        CustomAlert(
          alertType: AlertType(
            type: AlertTypes.information,
            alertTitle: 'add_your_desired_crypto'.tr,
            alertDesc: 'if_crypto_currency_you_want_not_in_list'.tr,
            button: 'add_your_desired_crypto'.tr,
          ),
          needTitle: false,
          needIcon: false,
          needCloseButton: false,
          isDismissible: false,
          onTap: () => WebUrlLauncherController().launchUrlByPlatForm(
            webViewTitle: 'survey'.tr,
            url: SurveyUrls.surveyUrl,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      controller: scrollControllerManager.getController(
        ScrollControllerManager.marketScrollKey,
      ),
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) => <Widget>[
        CustomCollapsingAppBar(
          expandedHeight: 180,
          child: Padding(
            padding: globalMargin * 4,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomCryptoSearchBar(
                        hintText: 'search_among_crypto'.tr,
                        initialValue:
                            cryptoSearchController.getSelectedKeyword.value,
                      ),
                    ),

                    // const SizedBox(width: 8),
                    // InkWell(
                    //   borderRadius: globalBorderRadius * 2,
                    //   highlightColor:
                    //       theme.colorScheme.primary.withValues(alpha: 0.08),
                    //   splashColor:
                    //       theme.colorScheme.primary.withValues(alpha: 0.08),
                    //   child: GetBuilder<CryptoSearchController>(
                    //     init: cryptoSearchController,
                    //     builder: (controller) => Container(
                    //       decoration: BoxDecoration(
                    //         border: Border.all(
                    //           color: theme.colorScheme.secondaryContainer,
                    //         ),
                    //         borderRadius: globalBorderRadius * 2,
                    //       ),
                    //       padding: globalMarginAll * 2,
                    //       child: Icon(
                    //         Iconsax.setting_4_linear,
                    //         color:
                    //             cryptoSearchController.getSelectedSortType.value !=
                    //                     SortType.defaultSort
                    //                 ? theme.colorScheme.primary
                    //                 : theme.colorScheme.outline,
                    //       ),
                    //     ),
                    //   ),
                    //   onTap: () {
                    //     CustomModalBottomSheet(
                    //       bottomSheetModal: SortCryptoModal(
                    //         onClose: (sortType) {
                    //           //apply filter only if sort type is different from current selected sort type
                    //           if (sortType !=
                    //               cryptoSearchController
                    //                   .getSelectedSortType.value) {
                    //             cryptoSearchController.selectedSortType = sortType;
                    //           }
                    //           //update the state to apply the filter
                    //           setState(() {});
                    //         },
                    //       ),
                    //     ).openBottomSheet(context: context);
                    //   },
                    // )
                  ],
                ),
                surveySection,
              ],
            ),
          ),
        ),
        // SliverPadding(
        //   padding: globalMargin * 4,
        //   sliver: SliverPersistentHeader(
        //     pinned: true,
        //     floating: false,
        //     delegate: SliverAppBarDelegate(
        //       color: theme.colorScheme.surface,
        //       tabBar: getCryptoTabBar(
        //         theme: theme,
        //         tabController: tabController,
        //         cryptoList: cryptoList,
        //       ),
        //     ),
        //   ),
        // ),
      ],
      body: getCryptoTabBarView(
        tabController: tabController,
        cryptoList: cryptoList,
      ),
    );
  }
}
