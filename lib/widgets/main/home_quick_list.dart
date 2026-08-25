// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../crypto/crypto_tab_bar.dart';
import '/../controllers/crypto/crypto_search_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto_sort_type.dart';
import '/../res/enum/crypto_list_type.dart';
import '/../res/enum/crypto_sort_types.dart';
import '/../res/key/all_controllers_key.dart';

class HomeQuickList extends StatefulWidget {
  const HomeQuickList({super.key});

  @override
  State<HomeQuickList> createState() => _HomeQuickListState();
}

class _HomeQuickListState extends State<HomeQuickList>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  List<CryptoSortType> cryptoList = cryptoSortTypeList(
    params: CryptoSortTypeListParams(
      length: 5,
      type: CryptoListType.quickAccess,
    ),
  );

  CryptoSearchController searchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: cryptoList.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Card(
      margin: globalMargin * 4,
      color: theme.colorScheme.surfaceContainerLowest,
      shadowColor: theme.colorScheme.outlineVariant,
      shape: RoundedRectangleBorder(borderRadius: globalBorderRadius * 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // getCryptoTabBar(
          //   theme: theme,
          //   tabController: tabController,
          //   cryptoList: cryptoList,
          // ),
          SizedBox(
            height: 400,
            child: getCryptoTabBarView(
              tabController: tabController,
              cryptoList: cryptoList,
            ),
          ),
        ],
      ),
    );
  }
}
